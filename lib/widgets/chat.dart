import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:chatu/l10n/app_localizations.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'dart:math';

import '../models/message.dart';
import '../models/button.dart';
import '../models/conversation.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/message_bubble.dart';
import '../widgets/button_response_widget.dart';
import '../widgets/menu_item.dart';
import '../widgets/icon_button_dropdown_chips.dart';
import '../widgets/bot_mention_overlay.dart';
import '../colors.dart' as colors;
import '../textsize.dart' as sizes;
import '../config/bot_config.dart';
import '../config/animation_config.dart';

@immutable
class Chat extends StatefulWidget {
  final Conversation? conversation;
  final Function(String, {String? displayText, bool isHidden, String? messageType}) onMessageSend;
  final List<Message> messages;
  final bool isTyping;
  final VoidCallback onPinnedMessagesChanged;
  final Function(Message) onMessageSelectedForSidebar;
  final Message? selectedMessageForSidebar;
  final Map<String, String> queryParameters;
  final String? proxyUrl;
  final Key? botMentionKey;
  final void Function(Rect rect)? onBookmarkButtonBuilt;

  const Chat({
    super.key,
    required this.conversation,
    required this.onMessageSend,
    required this.messages,
    required this.isTyping,
    required this.onPinnedMessagesChanged,
    required this.onMessageSelectedForSidebar,
    required this.selectedMessageForSidebar,
    required this.queryParameters,
    required this.proxyUrl,
    this.botMentionKey,
    this.onBookmarkButtonBuilt,
  });

  @override
  State<Chat> createState() => ChatState();
}

// ── Animated entrance wrapper ──────────────────────────────────────────────
class _AnimatedMessageEntry extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final VoidCallback? onAnimationComplete;

  const _AnimatedMessageEntry({super.key, required this.child, this.delay = Duration.zero, this.onAnimationComplete});

  @override
  State<_AnimatedMessageEntry> createState() => _AnimatedMessageEntryState();
}

class _AnimatedMessageEntryState extends State<_AnimatedMessageEntry>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AnimationConfig.messageEntryDuration,
    );
    _opacity = CurvedAnimation(parent: _ctrl, curve: AnimationConfig.messageEntryCurve);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: AnimationConfig.messageEntryCurve));

    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onAnimationComplete?.call();
      }
    });

    if (widget.delay == Duration.zero) {
      _ctrl.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: CurvedAnimation(parent: _ctrl, curve: AnimationConfig.messageEntryCurve),
      axisAlignment: -1.0,
      child: FadeTransition(
        opacity: _opacity,
        child: SlideTransition(position: _slide, child: widget.child),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class ChatState extends State<Chat> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ItemScrollController _itemScrollController = ItemScrollController();
  final List<String> _inputHistory = []; // stores previous inputs
  int _historyIndex = -1; // keeps track of history navigation

  // History messages that should render instantly (no animation)
  final Set<String> _animatedMessageIds = {};
  // Messages currently in the layout (history + revealed new ones)
  final Set<String> _visibleMessageIds = {};
  // Queue of new message IDs waiting to be revealed one by one
  final List<String> _revealQueue = [];
  bool _revealInProgress = false;
  // True only after the user sends a message — gates animation for bot responses.
  // Prevents history loads from being animated.
  bool _awaitingResponse = false;

  // Pill selection state — keyed by message ID so it survives list rebuilds
  final Map<String, int?> _selectedPillIndices = {};
  final Map<String, bool> _expandedPills = {};
  final Set<String> _lockedPills = {}; // messages where a pill has already been selected

  /// When a pill is clicked, stores the bot config of the message that
  /// contained the pill so the TypingIndicator shows the correct bot.
  /// Reset to null when a normal text message is sent instead.
  BotConfig? _pillTypingBotConfig;

  // ── Mention overlay state ──────────────────────────────────────────────
  bool _showMentionOverlay = false;
  String _mentionQuery = '';
  int _mentionHighlightIndex = -1;
  int _mentionTriggerOffset = -1;
  OverlayEntry? _mentionOverlayEntry;
  final LayerLink _mentionLayerLink = LayerLink();
  final GlobalKey _inputRowKey = GlobalKey();

  final List<MenuItem> allItems = [
    MenuItem('@mentor', getBotConfig('mentor').icon),
    MenuItem('@moses', getBotConfig('moses').icon),
    MenuItem('@sekretariat', getBotConfig('sekretariat').icon),
    MenuItem('@smalltalk', getBotConfig('smalltalk').icon),
  ];

  final List<MenuItem> selectedItems = [];

  void _addItem(String value) {
    final item = allItems.firstWhere((i) => i.value == value);
    setState(() {
      if (item != null) {
        selectedItems.add(item);
      }
    });
  }

  void _removeItem(MenuItem item) {
    setState(() {
      selectedItems.remove(item);
    });
  }

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
    _focusNode.onKeyEvent = _handleKeyEvent;
    final bot = "@${widget.queryParameters['bot']}";
    if (allItems.any((item) => item.value == bot)) {
      _addItem(bot);
    }
    
    // Pre-mark history messages so they appear instantly (no animation)
    for (var message in widget.messages) {
      _animatedMessageIds.add(message.id);
      _visibleMessageIds.add(message.id);
      if (message.selectedButtonIndex != null) {
        _selectedPillIndices[message.id] = message.selectedButtonIndex;
        _lockedPills.add(message.id);
        _expandedPills[message.id] = false;
      }
    }

    // Listen for @-mention triggers in the text field
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(Chat oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Conversation switched → show all new history instantly, cancel any pending reveal
    if (widget.conversation?.id != oldWidget.conversation?.id) {
      _dismissMentionOverlay();
      _revealQueue.clear();
      _revealInProgress = false;
      _awaitingResponse = widget.isTyping;
      _pillTypingBotConfig = null;
      for (var message in widget.messages) {
        _animatedMessageIds.add(message.id);
        _visibleMessageIds.add(message.id);
      }
    } else {
      // Same conversation — collect unseen messages in chronological (oldest-first) order.
      final unseen = widget.messages.reversed
          .where((m) =>
              !_animatedMessageIds.contains(m.id) &&
              !_visibleMessageIds.contains(m.id) &&
              !_revealQueue.contains(m.id))
          .toList();

      if (unseen.isNotEmpty) {
        if (!_awaitingResponse) {
          // Not expecting a response — these are history / async loads → show instantly
          for (final m in unseen) {
            _animatedMessageIds.add(m.id);
            _visibleMessageIds.add(m.id);
          }
        } else {
          // Expecting a response — find the last user message, show it instantly,
          // and only animate bot messages after it.
          int lastUserIndex = -1;
          for (int i = unseen.length - 1; i >= 0; i--) {
            if (unseen[i].isMine) {
              lastUserIndex = i;
              break;
            }
          }

          final toQueue = <String>[];
          for (int i = 0; i < unseen.length; i++) {
            final m = unseen[i];
            if (i <= lastUserIndex) {
              // User message or anything before it → show instantly
              _animatedMessageIds.add(m.id);
              _visibleMessageIds.add(m.id);
            } else {
              // Bot message after user's last send → animate
              toQueue.add(m.id);
            }
          }

          if (toQueue.isNotEmpty) {
            _revealQueue.addAll(toQueue);
            _awaitingResponse = false; // consumed; reset so further history loads don't animate
            _startReveal();
          }
        }
      }
    }

    // Ensure pill state is up to date for all visible messages
    if (widget.conversation?.id != oldWidget.conversation?.id ||
        widget.messages.length != oldWidget.messages.length) {
      for (var message in widget.messages) {
        if (message.selectedButtonIndex != null) {
          _selectedPillIndices[message.id] = message.selectedButtonIndex;
          _lockedPills.add(message.id);
          _expandedPills.putIfAbsent(message.id, () => false);
        }
      }
    }
  }

  /// Starts the sequential reveal if not already running.
  void _startReveal() {
    if (_revealInProgress || _revealQueue.isEmpty) return;
    _revealInProgress = true;
    _revealNext();
  }

  /// Reveals the next queued message, then schedules the one after it.
  void _revealNext() {
    if (!mounted || _revealQueue.isEmpty) {
      _revealInProgress = false;
      return;
    }
    final id = _revealQueue.removeAt(0);

    Message? msg;
    try {
      msg = widget.messages.firstWhere((m) => m.id == id);
    } catch (_) {}

    setState(() {
      _visibleMessageIds.add(id);
    });

    bool willTypewrite = false;
    if (msg != null) {
      final isHistory = _animatedMessageIds.contains(msg.id);
      final shouldTypewrite = !isHistory && !msg.isMine;
      if (shouldTypewrite && msg.type != 'websitepreview') {
        willTypewrite = true;
      }
    }

    if (!willTypewrite) {
      // Wait for animation + pause before revealing next message
      Future.delayed(AnimationConfig.messageRevealDelay, () {
        if (mounted) _revealNext();
      });
    }
  }

  @override
  void dispose() {
    _revealInProgress = false; // stop any pending reveal callbacks from calling setState
    _revealQueue.clear();
    _controller.removeListener(_onTextChanged);
    _dismissMentionOverlay();
    _focusNode.dispose();
    super.dispose();
  }

  // ── Mention overlay helpers ────────────────────────────────────────────

  /// Scans backwards from the cursor to find an `@` trigger and updates
  /// the overlay state accordingly.
  void _onTextChanged() {
    final text = _controller.text;
    final cursorPos = _controller.selection.baseOffset;

    if (cursorPos < 0) {
      _dismissMentionOverlay();
      return;
    }

    // Walk backwards from cursor to find the nearest `@`
    int triggerIndex = -1;
    for (int i = cursorPos - 1; i >= 0; i--) {
      final ch = text[i];
      if (ch == '@') {
        // Only trigger if `@` is at the start or preceded by whitespace
        if (i == 0 || text[i - 1] == ' ' || text[i - 1] == '\n') {
          triggerIndex = i;
        }
        break;
      }
      if (ch == ' ' || ch == '\n') break; // stop if we hit whitespace
    }

    if (triggerIndex >= 0) {
      final query = text.substring(triggerIndex + 1, cursorPos).toLowerCase();
      setState(() {
        _mentionTriggerOffset = triggerIndex;
        _mentionQuery = query;
        _mentionHighlightIndex = -1;
      });
      _showMentionOverlayIfNeeded();
    } else {
      _dismissMentionOverlay();
    }
  }

  /// Returns the bot items that match the current query and are not yet selected.
  List<MenuItem> get _filteredMentionItems {
    final available = allItems.where((item) => !selectedItems.contains(item));
    if (_mentionQuery.isEmpty) return available.toList();
    return available.where((item) {
      final botId = item.value.replaceFirst('@', '');
      final config = getBotConfig(botId);
      return item.value.toLowerCase().contains(_mentionQuery) ||
          config.displayName.toLowerCase().contains(_mentionQuery) ||
          config.id.toLowerCase().contains(_mentionQuery);
    }).toList();
  }

  void _showMentionOverlayIfNeeded() {
    final filtered = _filteredMentionItems;
    if (filtered.isEmpty) {
      _dismissMentionOverlay();
      return;
    }
    if (_showMentionOverlay) {
      // Already visible — just rebuild to update filter / highlight
      _mentionOverlayEntry?.markNeedsBuild();
      return;
    }
    _showMentionOverlay = true;
    _mentionOverlayEntry = OverlayEntry(
      builder: (_) {
        final box = _inputRowKey.currentContext?.findRenderObject() as RenderBox?;
        final width = box?.size.width ?? 300;
        return Stack(
          children: [
            // Full-screen tap catcher for outside-click dismissal
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _dismissMentionOverlay,
              ),
            ),
            BotMentionOverlay(
              items: _filteredMentionItems,
              highlightedIndex: _mentionHighlightIndex,
              onSelected: _onMentionSelected,
              layerLink: _mentionLayerLink,
              targetWidth: width,
              onHover: (index) {
                setState(() {
                  _mentionHighlightIndex = index;
                });
                _mentionOverlayEntry?.markNeedsBuild();
              },
            ),
          ],
        );
      },
    );
    Overlay.of(context).insert(_mentionOverlayEntry!);
  }

  void _dismissMentionOverlay() {
    if (!_showMentionOverlay) return;
    _mentionOverlayEntry?.remove();
    _mentionOverlayEntry = null;
    setState(() {
      _showMentionOverlay = false;
      _mentionQuery = '';
      _mentionHighlightIndex = -1;
      _mentionTriggerOffset = -1;
    });
  }

  void _onMentionSelected(MenuItem item) {
    // Remove the @query text from the input
    final text = _controller.text;
    final cursorPos = _controller.selection.baseOffset;
    final before = text.substring(0, _mentionTriggerOffset);
    final after = cursorPos < text.length ? text.substring(cursorPos) : '';
    _controller.text = (before + after).trimLeft();
    _controller.selection = TextSelection.collapsed(
      offset: before.trimLeft().length,
    );

    // Add as chip via existing logic
    _addItem(item.value);
    _dismissMentionOverlay();
    _focusNode.requestFocus();
  }

  void _sendMessage() {
    // Strip any residual @-query text before sending
    _dismissMentionOverlay();
    if (_controller.text.trim().isNotEmpty) {
      _inputHistory.insert(0, _controller.text.trim()); // store in history
      _historyIndex = -1; // reset history navigation
      _clearButtons();
      // Normal text send — clear any pill-triggered bot override
      setState(() {
        _pillTypingBotConfig = null;
        _awaitingResponse = true; // expect animated bot responses
      });
      widget.onMessageSend((selectedItems.map((item) => item.value).join(' ') + ' ' + _controller.text.trim()).trim());
      _controller.clear();
      _focusNode.requestFocus();
      scrollToMessage(0);
    }
  }

  // key event handling for history navigation
  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent) {
      // ── Mention overlay navigation takes priority ──
      if (_showMentionOverlay) {
        final filtered = _filteredMentionItems;
        if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
          setState(() {
            if (_mentionHighlightIndex == -1) {
              _mentionHighlightIndex = 0;
            } else if (_mentionHighlightIndex < filtered.length - 1) {
              _mentionHighlightIndex++;
            } else {
              _mentionHighlightIndex = -1;
            }
          });
          _mentionOverlayEntry?.markNeedsBuild();
          return KeyEventResult.handled;
        } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
          setState(() {
            if (_mentionHighlightIndex == -1) {
              _mentionHighlightIndex = filtered.length - 1;
            } else if (_mentionHighlightIndex > 0) {
              _mentionHighlightIndex--;
            }
          });
          _mentionOverlayEntry?.markNeedsBuild();
          return KeyEventResult.handled;
        } else if (event.logicalKey == LogicalKeyboardKey.escape) {
          _dismissMentionOverlay();
          return KeyEventResult.handled;
        }
      }

      // ── Enter / Shift+Enter ──
      if (event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.numpadEnter) {
        final isShiftPressed = HardwareKeyboard.instance.isShiftPressed;
        if (isShiftPressed) {
          // Shift+Enter → insert a newline
          final text = _controller.text;
          final selection = _controller.selection;
          final newText = text.replaceRange(selection.start, selection.end, '\n');
          _controller.value = TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: selection.start + 1),
          );
          return KeyEventResult.handled;
        } else {
          // Plain Enter → send message or select mention
          if (_showMentionOverlay) {
            final filtered = _filteredMentionItems;
            if (filtered.isNotEmpty && _mentionHighlightIndex >= 0 && _mentionHighlightIndex < filtered.length) {
              _onMentionSelected(filtered[_mentionHighlightIndex]);
            } else {
              _sendMessage();
            }
          } else {
            _sendMessage();
          }
          return KeyEventResult.handled;
        }
      }

      // ── Default: history navigation ──
      if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        _navigateHistory(up: true);
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        _navigateHistory(up: false);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void _navigateHistory({required bool up}) {
    if (_inputHistory.isEmpty) return;

    setState(() {
      if (up) {
        _historyIndex = (_historyIndex + 1).clamp(0, _inputHistory.length - 1);
      } else {
        _historyIndex = (_historyIndex - 1).clamp(-1, _inputHistory.length - 1);
      }

      _controller.text = _historyIndex >= 0 ? _inputHistory[_historyIndex] : "";
      _controller.selection = TextSelection.fromPosition(TextPosition(offset: _controller.text.length));
    });
  }

  void _onButtonClick(Button button, String messageId) {
    _clearButtons();
    _awaitingResponse = true; // expect animated bot responses

    // Capture the bot that sent this pill message so the TypingIndicator
    // reflects the correct bot while the response is loading.
    try {
      final pillMessage = widget.messages.firstWhere((m) => m.id == messageId);
      setState(() {
        _pillTypingBotConfig = getBotConfig(pillMessage.owner);
      });
    } catch (_) {
      // message not found — fall back to default behaviour
    }

    if (!_lockedPills.contains(messageId)) {
      // First pill click — set active, lock, send hidden
      setState(() {
        _selectedPillIndices[messageId] = button.index;
        _expandedPills[messageId] = false;
        _lockedPills.add(messageId);
      });
      
      // Persist the selection
      try {
        final message = widget.messages.firstWhere((m) => m.id == messageId);
        message.selectedButtonIndex = button.index;
        widget.conversation?.updateMessage(message); // Properly triggers list re-assignment for Hive deep save
      } catch (e) {
        // message not found in the list, ignore
      }

      widget.onMessageSend(button.payload, displayText: button.title, messageType: 'pill');
    } else {
      // Subsequent pill click — insert a visible pill-chip message, send to API
      setState(() {
        _expandedPills[messageId] = false;
      });
      widget.onMessageSend(button.payload, displayText: button.title, messageType: 'pill');
    }
    scrollToMessage(0);
  }

  void _clearButtons() {
    // Currently a no-op. Pill clearing is handled via lock/select state.
  }

  /// Renders a pill-type message as a right-aligned active-styled chip
  Widget _buildPillMessage(BuildContext context, Message message) {
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 20.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            foregroundColor: colors.of(context).pillsTextActive,
            backgroundColor: colors.of(context).pillsBgActive,
            disabledForegroundColor: colors.of(context).pillsTextActive,
            disabledBackgroundColor: colors.of(context).pillsBgActive,
            side: BorderSide.none,
            elevation: 3,
            shadowColor: colors.of(context).pillsShadow,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            textStyle: TextStyle(fontSize: sizes.pillButtonText, fontWeight: FontWeight.w900),
          ),
          onPressed: null, // Not interactive — just a visual indicator
          child: Text(message.content),
        ),
      ),
    );
  }

  void _sendMessageFromButton(String payload, String displayText) {
    widget.onMessageSend(payload, displayText: displayText);
  }

  // scrolls to a specific message by finding its position
  void scrollToMessage(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _itemScrollController.scrollTo(
        index: index,
        duration: AnimationConfig.chatScrollDuration,
        curve: AnimationConfig.chatScrollCurve,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 82),
          child: ScrollablePositionedList.builder(
            itemScrollController: _itemScrollController,
            padding: const EdgeInsets.symmetric(vertical: 22.0),
            reverse: true,
            itemCount: widget.messages.length + (widget.isTyping ? 1 : 0),
            itemBuilder: (context, index) {
              if (widget.isTyping && index == 0) {
                // Priority: pill click bot > @-chip bot > grey default bot
                final BotConfig? typingBotConfig = _pillTypingBotConfig ??
                    (selectedItems.isNotEmpty
                        ? getBotConfig(selectedItems.first.value.replaceFirst('@', ''))
                        : null);
                return TypingIndicator(botConfig: typingBotConfig);
              }

              final messageIndex = [index - (widget.isTyping ? 1 : 0), 0].reduce(max);
              if (messageIndex >= widget.messages.length) return SizedBox.shrink();
              final message = widget.messages[messageIndex];

              // Not yet revealed — take no space
              if (!_visibleMessageIds.contains(message.id)) {
                return SizedBox.shrink();
              }

              // Already seen (history or previously animated) — render plain
              final isHistory = _animatedMessageIds.contains(message.id);
              // Typewriter applies to freshly revealed bot messages only
              final shouldTypewrite = !isHistory && !message.isMine;

              final firstBotMessage = widget.messages.lastWhere(
                (msg) => !msg.isMine,
                orElse: () => widget.messages.firstWhere((msg) => !msg.isMine, orElse: () => widget.messages.first),
              );
              final isFirstBotMessage = message.id == firstBotMessage.id;

              final messageWidget = Column(
                key: ValueKey('msg_${message.id}'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (message.type == "pill")
                    _buildPillMessage(context, message)
                  else if (message.type != "websitepreview" && message.type != "table")
                    MessageBubble(
                      conversation: widget.conversation,
                      message: message,
                      isLastMessage: messageIndex == 0,
                      onPinnedMessagesChanged: widget.onPinnedMessagesChanged,
                      onMessageSelectedForSidebar: widget.onMessageSelectedForSidebar,
                      isSelectedForSidebar: widget.selectedMessageForSidebar == message,
                      onMessageSend: widget.onMessageSend,
                      child: Text(message.content),
                      proxyUrl: widget.proxyUrl,
                      enableTypewriter: shouldTypewrite,
                      onBookmarkButtonBuilt: isFirstBotMessage ? widget.onBookmarkButtonBuilt : null,
                      onTypewriterComplete: shouldTypewrite
                          ? () {
                              if (mounted) {
                                setState(() {
                                  _animatedMessageIds.add(message.id);
                                });
                                _revealNext();
                              }
                            }
                          : null,
                      pillsWidget: (message.buttons != null && message.buttons!.isNotEmpty)
                          ? ButtonResponseWidget(
                              messageId: message.id,
                              buttons: message.buttons!,
                              onButtonClick: (button) => _onButtonClick(button, message.id),
                              selectedIndex: _selectedPillIndices[message.id],
                              isExpanded: _expandedPills[message.id] ?? false,
                              onExpandToggle: () {
                                setState(() {
                                  _expandedPills[message.id] = !(_expandedPills[message.id] ?? false);
                                });
                              },
                              activeColor: getBotConfig(message.owner).color,
                            )
                          : null,
                    ),
                ],
              );

              if (isHistory) return messageWidget;

              return _AnimatedMessageEntry(
                key: ValueKey('anim_${message.id}'),
                onAnimationComplete: shouldTypewrite
                    ? null // typewriter's onTypewriterComplete handles marking as animated
                    : () {
                  if (mounted) {
                    setState(() {
                      _animatedMessageIds.add(message.id);
                    });
                  }
                },
                child: messageWidget,
              );

            },

          ),
        ),

        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              color: colors.of(context).blackOrWhite,
            ),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8.0,
                      children: selectedItems.map((item) {
                        final botId = item.value.replaceFirst('@', '');
                        final cfg = getBotConfig(botId);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Chip(
                            avatar: Icon(item.icon, size: 22, color: cfg.color),
                            label: Text(
                              item.value,
                              style: TextStyle(color: cfg.color, fontWeight: FontWeight.w600),
                            ),
                            deleteIcon: Icon(Icons.close, color: cfg.color),
                            onDeleted: () => _removeItem(item),
                            backgroundColor: cfg.color.withOpacity(0.18),
                            side: BorderSide(color: cfg.color.withOpacity(0.4), width: 1.0),
                          ),
                        );
                      }).toList(),
                    ),
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6.0),
                          child: IconButtonDropdownChips(
                            key: widget.botMentionKey,
                            addItem: _addItem,
                            allItems: allItems,
                            selectedItems: selectedItems,
                          ),
                        ),
                        Expanded(
                          child: CompositedTransformTarget(
                            key: _inputRowKey,
                            link: _mentionLayerLink,
                            child: TextField(
                                controller: _controller,
                                focusNode: _focusNode,
                                maxLines: null,
                                textInputAction: TextInputAction.newline,
                                decoration: InputDecoration(
                                  hintText: AppLocalizations.of(context)!.messageToChatu,
                                  hintStyle: TextStyle(color: colors.of(context).whiteVariantOrBlackVariant),
                                  filled: true,
                                  fillColor: colors.of(context).blackVariantOrWhiteVariant,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30.0),
                                    borderSide: BorderSide(color: colors.primary),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30.0),
                                    borderSide: BorderSide(color: colors.primary),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(30.0),
                                    borderSide: BorderSide(color: colors.primary),
                                  ),
                                ),
                              ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6.0),
                          child: IconButton(
                            tooltip: AppLocalizations.of(context)!.sendMessage,
                            icon: const Icon(Icons.send),
                            color: colors.primary,
                            onPressed: _sendMessage,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
