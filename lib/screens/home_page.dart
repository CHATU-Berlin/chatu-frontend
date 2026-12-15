import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:chatu/l10n/app_localizations.dart';
import 'dart:ui' as ui;

import '../models/conversation.dart';
import '../models/message.dart';
import '../services/conversation_repository.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import '../widgets/chat.dart';
import '../widgets/navbar.dart';
import '../widgets/sidebar.dart';
import '../colors.dart' as colors;
import '../textsize.dart' as sizes;
import '../config/animation_config.dart';
import '../config/deployment.dart';

import 'privacy_modal.dart';
import '../widgets/onboarding_overlay.dart';

class HomePage extends StatefulWidget {
  final String currentTheme;
  final Function(String) setTheme;
  final String currentLocale;
  final Function(String) setLanguage;
  final bool hasSeenPrivacyModal;
  final Function setPrivacyModalSeen;
  final Function deleteAllSettings;
  final Map<String, String> queryParameters;
  final String? proxyUrl;

  const HomePage({super.key,
    required this.currentTheme,
    required this.setTheme,
    required this.currentLocale,
    required this.setLanguage,
    required this.hasSeenPrivacyModal,
    required this.setPrivacyModalSeen,
    required this.deleteAllSettings,
    required this.queryParameters,
    required this.proxyUrl,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isTyping = false;
  bool? _hasSeenPrivacyModal;
  late List<Message> _messages = [];
  late List<Conversation> _conversations = [];
  late ConversationRepository _conversationRepository;
  Conversation? _activeConversation;
  final GlobalKey<ChatState> _chatKey = GlobalKey<ChatState>();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();  // For accessing drawer
  final GlobalKey _botMentionKey = GlobalKey();
  final GlobalKey _sidebarIconKey = GlobalKey();
  final GlobalKey _settingsKey = GlobalKey();
  final GlobalKey _menuKey = GlobalKey();
  Rect? _bookmarkRect;
  Message? _selectedMessageForSidebar;
  String? _lastSeenMessageIdForSidebar;
  bool _isSidebarVisible = false;  // Track if user wants sidebar visible
  bool _hasCompletedOnboarding = true;  // Default true to avoid flash; loaded from storage
  
  // Use ValueNotifier to avoid setState during resize - much more performant
  final ValueNotifier<double> _sidebarWidthNotifier = ValueNotifier<double>(300.0);
  
  // Safety flag to prevent updates during disposal
  bool _isDisposing = false;

  @override
  void initState() {
    super.initState();
    _initializeConversations();
    _loadPrivacyModalSeen();
    _loadSidebarWidth();
    _loadOnboardingCompleted();
  }

  @override
  void setState(VoidCallback fn) {
    // Safety check: only call setState if still mounted and not disposing
    if (mounted && !_isDisposing) {
      super.setState(fn);
    }
  }

  @override
  void didUpdateWidget(HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);

    // When the user changes the language setting, also notify the backend API
    if (widget.currentLocale != oldWidget.currentLocale && _activeConversation != null) {
      setLanguage(_resolveLanguageCode(), _activeConversation!.id);
    }
  }

  @override
  void dispose() {
    _isDisposing = true;
    _sidebarWidthNotifier.dispose();
    super.dispose();
  }

  /// Resolves the effective language ISO code from the user's locale setting.
  /// Uses the user's explicit choice, or falls back to the browser locale for 'system'.
  String _resolveLanguageCode() {
    if (widget.currentLocale != 'system') {
      return widget.currentLocale;
    }
    return ui.window.locale.languageCode;
  }

  void _loadOnboardingCompleted() async {
    bool completed = await StorageService.loadOnboardingCompleted();
    setState(() {
      _hasCompletedOnboarding = completed;
    });
  }

  void _completeOnboarding() {
    setState(() {
      _hasCompletedOnboarding = true;
    });
    StorageService.saveOnboardingCompleted(true);
  }

  void _resetOnboarding() {
    setState(() {
      _hasCompletedOnboarding = false;
    });
    StorageService.saveOnboardingCompleted(false);
  }

  void _loadSidebarWidth() async {
    double width = await StorageService.loadSidebarWidth();
    _sidebarWidthNotifier.value = width;
  }

  void _loadPrivacyModalSeen() async {
    bool seen = await StorageService.loadPrivacyModalSeen();

    setState(() {
      _hasSeenPrivacyModal = seen;
    });

    if (!seen) {
      Future.delayed(Duration.zero, () => PrivacyModal.showPrivacyModal(context, () {
        widget.setPrivacyModalSeen();
        setState(() {
          _hasSeenPrivacyModal = true;
        });
      }));
    }
  }

  Future<void> _initializeConversations() async {
    _conversationRepository = await ConversationRepository.create();
    final conversations = _conversationRepository.getAllConversations();

    setState(() {
      _conversations = List.from(conversations.reversed);

      if (_conversations.isNotEmpty) {
        _activeConversation = _conversations.first;
        _messages = List.from(_activeConversation!.messages.reversed);
      }
      _selectedMessageForSidebar = null;
      _isSidebarVisible = false;
      _lastSeenMessageIdForSidebar = null;
    });

    // if there are no messages, start a conversation and send bot introduction
    if (_conversations.isEmpty || _messages.isEmpty) {
      final newConversation = Conversation();

      await _conversationRepository.addConversation(newConversation);

      setState(() {
        _activeConversation = newConversation;
        _conversations = [_activeConversation!];
        _messages = [];
      });

      setLanguage(_resolveLanguageCode(), newConversation.id);

      if (widget.queryParameters['bot'] == null) {
        _addMessage('/who', isHidden: true); // trigger bot intro
      } else {
        _addMessage("/help{\"bot\":\"${widget.queryParameters['bot'] ?? ''}\"}", isHidden: true); // trigger bot intro
      }
    }
  }

  Future<void> _deleteConversation(Conversation conversation) async {
    await _conversationRepository.removeConversation(conversation);
    _initializeConversations();
  }

  Future<void> _renameConversation(Conversation conversation, String name) async {
    conversation.name = name;
    await _conversationRepository.updateConversation(conversation);
    setState(() {});
  }

  Future<void> _startNewConversation() async {
    final newConversation = Conversation();
    await _conversationRepository.addConversation(newConversation);
    final allConversations = _conversationRepository.getAllConversations();

    setState(() {
      _conversations = List.from(allConversations.reversed);
      _activeConversation = newConversation;
      _messages = [];
      _selectedMessageForSidebar = null;
      _isSidebarVisible = false;
      _lastSeenMessageIdForSidebar = null;
    });

    // if the conversation has no messages, send an introduction message from the bot
    if (_messages.isEmpty) {
      setLanguage(_resolveLanguageCode(), newConversation.id);

      if (widget.queryParameters['bot'] == null) {
        _addMessage('/who', isHidden: true); // trigger bot intro
      } else {
        _addMessage("/help{\"bot\":\"${widget.queryParameters['bot'] ?? ''}\"}", isHidden: true); // trigger bot intro
      }
    }
  }

  void _selectConversation(Conversation conversation) {
    setState(() {
      _activeConversation = conversation;
      _messages = List.from(conversation.messages.reversed);
      _selectedMessageForSidebar = null;
      _isSidebarVisible = false;
      _lastSeenMessageIdForSidebar = null;
    });
  }

  Future<void> launchChaTUStatsURL() async {
    final url = statsUrl;
    if (url == null) return;
    if (await canLaunchUrl(url)) {
      await launchUrl(
        url,
        webOnlyWindowName: '_blank',
      );
    } else {
      throw 'Could not launch ChaTU stats $url';
    }
  }

  void _addMessage(String text, {String? displayText, bool isHidden = false, String? messageType}) async {
    // Messages starting with /blank are sent to the backend but not shown in the chat
    if (text.startsWith('/blank')) {
      isHidden = true;
    }

    if (_activeConversation == null) {
      await _startNewConversation();
    }

    final conversation = _activeConversation!;

    // a hidden message is not displayed in the chat (example usecase: /who command)
    if (!isHidden) {
      final message = Message(id: '', owner: 'myself', content: displayText ?? text, type: messageType ?? 'text');

      setState(() {
        _messages.insert(0, message);
      });

      conversation.addMessage(message);
      await _conversationRepository.updateConversation(conversation);
    }

    // fetch bot response
    bool responseReceived = false;
    Future<List<Message>> responseFuture = sendMessage(text, conversation.id, widget.setLanguage);

    Future.delayed(Duration(seconds: 1), () {
      if (!responseReceived) {
        setState(() {
          _isTyping = true;
        });
      }
    });

    List<Message> receivedMessages = await responseFuture;
    responseReceived = true;

    setState(() {
      _isTyping = false;
      for (var receivedMessage in receivedMessages) {
        _messages.insert(0, receivedMessage);
        conversation.addMessage(receivedMessage);

        // Auto-show sidebar if a new message has sidebar content
        if (receivedMessage.sidebarCards != null && receivedMessage.sidebarCards!.isNotEmpty ||
            receivedMessage.sidebarHeader != null && receivedMessage.sidebarHeader!.isNotEmpty) {
          if (_selectedMessageForSidebar == null || _isSidebarVisible) {
            _isSidebarVisible = true;
            _lastSeenMessageIdForSidebar = receivedMessage.id;
          }
          _selectedMessageForSidebar = receivedMessage;
        }
      }
    });
    _chatKey.currentState?.scrollToMessage(0);
    await _conversationRepository.updateConversation(conversation);
  }

  void _deleteAllMessagesAndSettings() async {
    final conversations = _conversationRepository.getAllConversations();
    for (var conversation in conversations) {
      await _conversationRepository.removeConversation(conversation);
    }

    StorageService.resetAllSettings();

    setState(() {
      widget.deleteAllSettings();
      _initializeConversations();
      _loadPrivacyModalSeen();
    });
  }

  void _onMessageSelectedForSidebar(Message message) {
    setState(() {
      _selectedMessageForSidebar = message;
      _lastSeenMessageIdForSidebar = message.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_hasSeenPrivacyModal == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Messages to display in the results menu
    final List<Message> menuMessages = _messages.where((Message message) => message.isPinned).toList();

    return ValueListenableBuilder<double>(
      valueListenable: _sidebarWidthNotifier,
      builder: (context, sidebarWidth, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            const double navbarWidth = 300.0;
            const double minChatWidth = 385.0;
            
            // Calculate breakpoints dynamically
            final double totalWidth = constraints.maxWidth;
            
            // Check if there's sidebar content to show
            final bool hasSidebarContent = _selectedMessageForSidebar != null && 
                (_selectedMessageForSidebar!.sidebarCards != null && 
                 _selectedMessageForSidebar!.sidebarCards!.isNotEmpty ||
                 _selectedMessageForSidebar!.sidebarHeader != null && 
                 _selectedMessageForSidebar!.sidebarHeader!.isNotEmpty);
            
            // Right sidebar shows only when:
            // 1. There's enough space
            // 2. There's actual content to show
            // 3. User wants it visible
            final bool showRightSidebar = hasSidebarContent && 
                _isSidebarVisible &&
                totalWidth >= (navbarWidth + minChatWidth + sidebarWidth);
            
            // Left navbar collapses SECOND when not enough space for navbar + chat
            final bool showNavbar = totalWidth >= (navbarWidth + minChatWidth);
            
            // For backwards compatibility with existing code
            bool isWideScreen = showNavbar;

            final bool isSidebarCurrentlyOpen = showRightSidebar || (_scaffoldKey.currentState?.isEndDrawerOpen ?? false);

            if (isSidebarCurrentlyOpen && _selectedMessageForSidebar != null && _lastSeenMessageIdForSidebar != _selectedMessageForSidebar!.id) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && _lastSeenMessageIdForSidebar != _selectedMessageForSidebar?.id) {
                  setState(() {
                    _lastSeenMessageIdForSidebar = _selectedMessageForSidebar?.id;
                  });
                }
              });
            }

            final int unseenLinksCount = (isSidebarCurrentlyOpen || _selectedMessageForSidebar == null)
                ? 0
                : (_selectedMessageForSidebar!.id == _lastSeenMessageIdForSidebar
                    ? 0
                    : (_selectedMessageForSidebar!.sidebarCards?.where((card) => card.url != null && card.url!.isNotEmpty).length ?? 0));

        return Scaffold(
          key: _scaffoldKey,
          onEndDrawerChanged: (isOpened) {
            // Sync state when drawer is closed by tapping outside
            if (isOpened) {
              if (_selectedMessageForSidebar != null) {
                setState(() {
                  _lastSeenMessageIdForSidebar = _selectedMessageForSidebar!.id;
                });
              }
            } else if (!isOpened && !showRightSidebar) {
              setState(() {
                _isSidebarVisible = false;
                _selectedMessageForSidebar = null;  // Also reset message selection
              });
            }
          },
          body: Stack(
            children: [
              Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: colors.of(context).headerGradient,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    height: kToolbarHeight,
                    child: Row(
                      children: [
                        // Hamburger menu for narrow screens
                        if (!showNavbar)
                          IconButton(
                            key: !_hasCompletedOnboarding ? _menuKey : null,
                            icon: Icon(Icons.menu),
                            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                          ),
                        if (showNavbar) SizedBox(width: 300), // Reserve space for sidebar
                        Expanded(
                          child: Text(
                            "CHATU Bot",
                            textAlign: showNavbar ? TextAlign.start : TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        // Button to toggle/show right sidebar - always visible, greyed out when no content
                        IconButton(
                          key: !_hasCompletedOnboarding ? _sidebarIconKey : null,
                          icon: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(
                                // No content: always outline & greyed
                                // In drawer mode (narrow screen): always show outline (ready to open)
                                // In desktop mode (wide screen): show filled if visible, outline if hidden
                                !hasSidebarContent
                                    ? Icons.view_sidebar_outlined
                                    : (showRightSidebar && _isSidebarVisible) 
                                        ? Icons.view_sidebar
                                        : Icons.view_sidebar_outlined,
                                color: !hasSidebarContent ? colors.of(context).whiteOrBlack.withOpacity(0.25) : null,
                              ),
                              Positioned(
                                right: -6,
                                top: -6,
                                child: AnimatedScale(
                                  scale: unseenLinksCount > 0 ? 1.0 : 0.0,
                                  duration: AnimationConfig.badgeScaleDuration,
                                  curve: AnimationConfig.badgeScaleCurve,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: colors.sidebarUnreadLinks,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(
                                          color: colors.badgeShadowColor,
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 16,
                                      minHeight: 16,
                                    ),
                                    child: Center(
                                      child: Text(
                                        unseenLinksCount.toString(),
                                        style: TextStyle(
                                          color: colors.white,
                                          fontSize: sizes.badgeCount,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          tooltip: (showRightSidebar && _isSidebarVisible)
                              ? 'Hide sidebar' 
                              : AppLocalizations.of(context)!.sidebarPlaceholder,
                          onPressed: hasSidebarContent ? () {
                            setState(() {
                              if (showRightSidebar) {
                                // Desktop mode: toggle visibility
                                _isSidebarVisible = !_isSidebarVisible;
                                if (_isSidebarVisible && _selectedMessageForSidebar != null) {
                                  _lastSeenMessageIdForSidebar = _selectedMessageForSidebar!.id;
                                }
                              } else {
                                // Drawer mode: always set to visible and open drawer
                                _isSidebarVisible = true;
                                if (_selectedMessageForSidebar != null) {
                                  _lastSeenMessageIdForSidebar = _selectedMessageForSidebar!.id;
                                }
                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                  _scaffoldKey.currentState?.openEndDrawer();
                                });
                              }
                            });
                          } : null,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        if (showNavbar)
                          SizedBox(
                            width: 300,
                            height: MediaQuery.of(context).size.height,
                            child: Material(
                              borderRadius: BorderRadius.zero,
                              color: Theme.of(context).drawerTheme.backgroundColor,
                              child: Navbar(
                                conversations: _conversations,
                                currentTheme: widget.currentTheme,
                                currentLocale: widget.currentLocale,
                                setTheme: widget.setTheme,
                                setLanguage: widget.setLanguage,
                                deleteAllMessagesAndSettings: _deleteAllMessagesAndSettings,
                                launchChaTUStatsURL: statsUrl == null ? null : launchChaTUStatsURL,
                                onNewConversation: _startNewConversation,
                                onSelectConversation: _selectConversation,
                                activeConversation: _activeConversation,
                                onDeleteConversation: _deleteConversation,
                                onRenameConversation: _renameConversation,
                                widescreen: showNavbar,
                                isTyping: _isTyping,
                                onShowOnboarding: _resetOnboarding,
                                settingsKey: (showNavbar && !_hasCompletedOnboarding) ? _settingsKey : null,
                                onSelectPinnedMessage: (Message message) {
                                  final int index = _messages.indexWhere((msg) => (msg.content == message.content) && (msg.timestamp == message.timestamp));
                                  if (index != -1) {
                                    _chatKey.currentState?.scrollToMessage(index);
                                  } else {
                                    throw 'Cannot identify selected message';
                                  }
                                },
                                onUnpinMessage: (Message message) {
                                  setState(() {
                                    message.unpin();
                                    _activeConversation!.updateMessage(message);
                                  });
                                },
                                onRenamePinnedMessage: (Message message, String pinTitle) {
                                  setState(() {
                                    message.pinTitle = pinTitle;
                                    _activeConversation!.updateMessage(message);
                                  });
                                },
                              ),
                            ),
                          ),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: colors.of(context).blackOrWhite,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(16),
                                bottomLeft: Radius.circular(16),
                              ),
                            ),
                            clipBehavior: Clip.hardEdge,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Chat(
                                    key: _chatKey,
                                    conversation: _activeConversation,
                                    messages: _messages,
                                    onMessageSend: _addMessage,
                                    isTyping: _isTyping,
                                    onPinnedMessagesChanged: () {
                                      setState(() {}); // Force rebuild (AppBar) when a message is bookmarked/unbookmarked
                                    },
                                    onMessageSelectedForSidebar: (Message selectedMessage) {
                                      setState(() {
                                        if (_selectedMessageForSidebar == selectedMessage) {
                                          // Toggle off if clicking same message
                                          _selectedMessageForSidebar = null;
                                          _isSidebarVisible = false;
                                        } else {
                                          // Select new message
                                          _selectedMessageForSidebar = selectedMessage;
                                          
                                          // Check if message has sidebar content
                                          final bool hasContent = selectedMessage.sidebarCards != null && 
                                              selectedMessage.sidebarCards!.isNotEmpty ||
                                              selectedMessage.sidebarHeader != null && 
                                              selectedMessage.sidebarHeader!.isNotEmpty;
                                          
                                           if (hasContent) {
                                             // Auto-show sidebar when there's content
                                             _isSidebarVisible = true;
                                             _lastSeenMessageIdForSidebar = selectedMessage.id;
                                             
                                             // If on narrow screen (desktop sidebar not showing), open drawer
                                            if (!showRightSidebar) {
                                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                                _scaffoldKey.currentState?.openEndDrawer();
                                              });
                                            }
                                          }
                                        }
                                      });
                                    },
                                    selectedMessageForSidebar: _selectedMessageForSidebar,
                                    queryParameters: widget.queryParameters,
                                    proxyUrl: widget.proxyUrl,
                                    botMentionKey: !_hasCompletedOnboarding ? _botMentionKey : null,
                                    onBookmarkButtonBuilt: !_hasCompletedOnboarding ? (rect) {
                                      if (mounted && _bookmarkRect != rect) {
                                        setState(() {
                                          _bookmarkRect = rect;
                                        });
                                      }
                                    } : null,
                                  ),
                                ),
                                // Resize handle for desktop - only show when right sidebar is visible
                                if (showRightSidebar)
                                  MouseRegion(
                                    cursor: SystemMouseCursors.resizeColumn,
                                    child: GestureDetector(
                                      onPanUpdate: (details) {
                                        // Safety check: only update if still mounted and not disposing
                                        if (!_isDisposing && mounted) {
                                          // Directly update ValueNotifier - no setState needed!
                                          // This is much more performant and avoids the dispose error
                                          final newWidth = (_sidebarWidthNotifier.value - details.delta.dx)
                                              .clamp(200.0, 600.0);
                                          _sidebarWidthNotifier.value = newWidth;
                                        }
                                      },
                                      onPanEnd: (details) {
                                        // Save width to storage when resize ends
                                        StorageService.saveSidebarWidth(_sidebarWidthNotifier.value);
                                      },
                                      child: Container( // line between chatwindow and sidebar
                                        width: 8,
                                        color: Colors.transparent,
                                        child: Center(
                                          child: Container(
                                            width: 1,
                                            color: colors.of(context).sidebarCardBorder,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                // Right sidebar with variable width
                                if (showRightSidebar)
                                  SizedBox(
                                    width: sidebarWidth, // From ValueListenableBuilder
                                    height: MediaQuery.of(context).size.height,
                                    child: RightSidebar(message: _selectedMessageForSidebar, proxyUrl: widget.proxyUrl),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (!_hasCompletedOnboarding && _hasSeenPrivacyModal == true)
                OnboardingOverlay(
                  onComplete: _completeOnboarding,
                  botMentionKey: _botMentionKey,
                  sidebarIconKey: _sidebarIconKey,
                  settingsKey: _settingsKey,
                  menuKey: _menuKey,
                  bookmarkRect: _bookmarkRect,
                ),
            ],
          ),
          drawer: !showNavbar
              ? Drawer(
                  width: constraints.maxWidth * 0.8,  // 80% of screen width
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  child: Navbar(
                    conversations: _conversations,
                    currentTheme: widget.currentTheme,
                    currentLocale: widget.currentLocale,
                    setTheme: widget.setTheme,
                    setLanguage: widget.setLanguage,
                    deleteAllMessagesAndSettings: _deleteAllMessagesAndSettings,
                    launchChaTUStatsURL: statsUrl == null ? null : launchChaTUStatsURL,
                    onNewConversation: _startNewConversation,
                    onSelectConversation: _selectConversation,
                    activeConversation: _activeConversation,
                    onDeleteConversation: _deleteConversation,
                    onRenameConversation: _renameConversation,
                    widescreen: showNavbar,
                    isTyping: _isTyping,
                    onShowOnboarding: _resetOnboarding,
                    settingsKey: (!showNavbar && !_hasCompletedOnboarding) ? _settingsKey : null,
                    onSelectPinnedMessage: (Message message) {
                      final int index = _messages.indexWhere((msg) => (msg.content == message.content) && (msg.timestamp == message.timestamp));
                      if (index != -1) {
                        _chatKey.currentState?.scrollToMessage(index);
                      } else {
                        throw 'Cannot identify selected message';
                      }
                    },
                    onUnpinMessage: (Message message) {
                      setState(() {
                        message.unpin();
                        _activeConversation!.updateMessage(message);
                      });
                    },
                    onRenamePinnedMessage: (Message message, String pinTitle) {
                      setState(() {
                        message.pinTitle = pinTitle;
                        _activeConversation!.updateMessage(message);
                      });
                    },
                  ),
                )
              : null,
          endDrawer: (!showRightSidebar && hasSidebarContent)
              ? Drawer(
                  width: constraints.maxWidth * 0.8,  // 80% of screen width
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  child: RightSidebar(
                    message: _selectedMessageForSidebar, 
                    proxyUrl: widget.proxyUrl,
                  ),
                )
              : null,
        );  // Closes Scaffold
      },  // Closes LayoutBuilder builder
    );  // Closes LayoutBuilder
  },  // Closes ValueListenableBuilder builder
);  // Closes ValueListenableBuilder
  }
}
