import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:chatu/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_markdown/flutter_markdown.dart';


import '../models/conversation.dart';
import '../models/message.dart';
import '../services/api_service.dart';

import './weblink_preview.dart';
import '../colors.dart' as colors;
import '../textsize.dart' as sizes;
import '../utils/text_sanitizer.dart';
import '../config/bot_config.dart';
import './bot_icon.dart';
import '../config/animation_config.dart';

class MessageBubble extends StatefulWidget {
  final Conversation? conversation;
  final Message message;
  final bool isLastMessage;
  final VoidCallback onPinnedMessagesChanged;
  final Function(Message) onMessageSelectedForSidebar;
  final bool isSelectedForSidebar;
  final Function(String, {String? displayText, bool isHidden, String? messageType}) onMessageSend;
  final Widget child;
  final String? proxyUrl;
  final Widget? pillsWidget;
  final bool enableTypewriter;
  final VoidCallback? onTypewriterComplete;
  final void Function(Rect rect)? onBookmarkButtonBuilt;

  const MessageBubble({
    super.key,
    required this.conversation,
    required this.message,
    required this.isLastMessage,
    required this.onPinnedMessagesChanged,
    required this.onMessageSelectedForSidebar,
    required this.isSelectedForSidebar,
    required this.onMessageSend,
    required this.child,
    required this.proxyUrl,
    this.pillsWidget,
    this.enableTypewriter = false,
    this.onTypewriterComplete,
    this.onBookmarkButtonBuilt,
  });

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble>
    with SingleTickerProviderStateMixin {
  bool _isCopied = false;

  // ── Typewriter state ──────────────────────────────────────────────────
  int _displayedLength = 0;
  Timer? _typewriterTimer;
  bool _typewriterDone = false;
  late final AnimationController _cursorController;

  @override
  void initState() {
    super.initState();
    _cursorController = AnimationController(
      vsync: this,
      duration: AnimationConfig.typewriterCursorBlink,
    );
    if (widget.enableTypewriter) {
      _cursorController.repeat(reverse: true);
      _startTypewriter();
    } else {
      _typewriterDone = true;
      _displayedLength = widget.message.content.length;
    }
  }

  @override
  void dispose() {
    _typewriterTimer?.cancel();
    _cursorController.dispose();
    super.dispose();
  }

  void _startTypewriter() {
    final content = widget.message.content;
    _displayedLength = 0;
    final startTime = DateTime.now();
    
    final charDelayMs = AnimationConfig.typewriterCharDelay.inMilliseconds;

    _typewriterTimer = Timer.periodic(AnimationConfig.typewriterUpdateInterval, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      
      final elapsedMs = DateTime.now().difference(startTime).inMilliseconds;
      int targetLength = charDelayMs > 0 
          ? (elapsedMs / charDelayMs).floor() 
          : content.length;
          
      if (targetLength > content.length) {
        targetLength = content.length;
      }
      
      if (targetLength != _displayedLength) {
        setState(() {
          _displayedLength = targetLength;
        });
      }
      
      if (_displayedLength >= content.length) {
        timer.cancel();
        setState(() {
          _typewriterDone = true;
        });
        _cursorController.stop();
        widget.onTypewriterComplete?.call();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat.jm(Localizations.localeOf(context).languageCode);
    final formattedTime = timeFormat.format(widget.message.timestamp);
    final bool isPinned = widget.message.isPinned;
    final bool isSelectedForSidebar = widget.isSelectedForSidebar;
    bool isUpvoted = widget.message.rating > 0;
    bool isDownvoted = widget.message.rating < 0;

    // Resolve per-bot visual identity
    final botConfig = getBotConfig(widget.message.owner);

    return Align(
      alignment: widget.message.isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.9, // Ensure the total width of the row does not exceed 90%
        child: Row(
          mainAxisAlignment:
              widget.message.isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.message.isMine)
              Padding(
                padding: const EdgeInsets.only(left: 8.0, top: 16.0),
                child: Tooltip(
                  message: "@${widget.message.owner}",
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        widget.onMessageSend('/help{"bot":"${widget.message.owner}"}', isHidden: true);
                      },
                      // chatbot avatar icon message profile picture
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: botConfig.avatarBackgroundColor ?? botConfig.color,
                        child: BotIcon(
                          icon: botConfig.icon,
                          color: colors.white,
                          size: botConfig.icon is String ? 40.0 : 30.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Flexible(
              child: IntrinsicWidth(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 10.0),
                  decoration: BoxDecoration(
                    // user / chatbot message colors background
                    color: widget.message.isMine
                        ? colors.primary
                        : colors.of(context).messageBackground,
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: Column(
                    crossAxisAlignment: widget.message.isMine
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      // Bot name label (WhatsApp-style)
                      if (!widget.message.isMine)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0, left: 16.0, right: 16.0),
                          child: Text(
                            botConfig.displayName,
                            style: TextStyle(
                              fontSize: sizes.botName,
                              fontWeight: FontWeight.w700,
                              color: botConfig.color,
                            ),
                          ),
                        ),
                      // Message Content
                      Container(
                        margin: EdgeInsets.only(
                          top: widget.message.isMine ? 6.0 : 2.0,
                          left: 10.0,
                          right: 10.0,
                          bottom: 0.0,
                        ),
                        padding: const EdgeInsets.only(top: 6.0, left: 6.0, right: 6.0, bottom: 0.0),
                      child: RepaintBoundary(
                        child: Column(
                          crossAxisAlignment: widget.message.isMine
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            if (widget.message.type == "weblink")
                              WeblinkPreview(content: widget.message.content, proxyUrl: widget.proxyUrl, linkColor: botConfig.color)
                            else
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Flexible(
                                    child: MarkdownBody(
                                      data: TextSanitizer.ensureMarkdown(
                                        widget.enableTypewriter && !_typewriterDone
                                            ? widget.message.content.substring(0, _displayedLength)
                                            : widget.message.content,
                                      ),
                                      selectable: _typewriterDone,
                                      styleSheet: MarkdownStyleSheet(
                                        p: TextStyle(
                                          fontSize: sizes.messageContent,
                                          color: widget.message.isMine
                                              ? colors.white
                                              : colors.of(context).whiteOrBlack,
                                        ),
                                        blockquoteDecoration: BoxDecoration(
                                          color: colors.of(context).blockquoteBg,
                                          border: Border(
                                            left: BorderSide(
                                              color: botConfig.color,
                                              width: 4.0,
                                            ),
                                          ),
                                          borderRadius: BorderRadius.circular(4.0),
                                        ),
                                        blockquote: TextStyle(
                                          fontSize: sizes.messageContent,
                                          color: widget.message.isMine
                                              ? colors.white.withOpacity(0.9)
                                              : colors.of(context).whiteOrBlack.withOpacity(0.8),
                                          fontStyle: FontStyle.italic,
                                        ),
                                        codeblockDecoration: BoxDecoration(
                                          color: colors.of(context).codeblockBg,
                                          borderRadius: BorderRadius.circular(8.0),
                                        ),
                                        a: TextStyle(
                                          color: botConfig.color,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                      onTapLink: (text, href, title) async {
                                        if (href != null && await canLaunch(href)) {
                                          await launch(href, forceSafariVC: false, forceWebView: false);
                                        } else {
                                          throw 'Could not launch $href';
                                        }
                                      },
                                    ),
                                  ),
                                  // Blinking cursor while typewriter is active
                                  if (widget.enableTypewriter && !_typewriterDone)
                                    FadeTransition(
                                      opacity: _cursorController,
                                      child: Container(
                                        width: 2,
                                        height: 20,
                                        margin: const EdgeInsets.only(left: 1, bottom: 2),
                                        decoration: BoxDecoration(
                                          color: botConfig.color,
                                          borderRadius: BorderRadius.circular(1),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      ),
                      // Pills widget (if any) — rendered inside the bubble
                      if (widget.pillsWidget != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 10.0, right: 10.0, top: 4.0),
                          child: widget.pillsWidget!,
                        ),
                      // Row for Time & Buttons
                      Padding(
                        padding: const EdgeInsets.only(left: 18.0, top: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Timestamp
                            Text(
                              formattedTime,
                              style: TextStyle(
                                  fontSize: sizes.timestamp,
                                  color: widget.message.isMine
                                      ? colors.whiteVariant
                                      : colors.of(context).whiteVariantOrBlackVariant),
                            ),
                            // Interaction Buttons
                            // TODO: 
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Pin Button
                                if (!widget.message.isMine)
                                  Builder(
                                    builder: (bookmarkCtx) {
                                      if (widget.onBookmarkButtonBuilt != null) {
                                        WidgetsBinding.instance.addPostFrameCallback((_) {
                                          final renderBox = bookmarkCtx.findRenderObject() as RenderBox?;
                                          if (renderBox != null && renderBox.hasSize) {
                                            final position = renderBox.localToGlobal(Offset.zero);
                                            widget.onBookmarkButtonBuilt!(position & renderBox.size);
                                          }
                                        });
                                      }
                                      return _buildIconButton(
                                        isPinned ? Icons.bookmark : Icons.bookmark_outline,
                                        isPinned
                                            ? AppLocalizations.of(context)!.messageInteractionUnpinTooltip
                                            : AppLocalizations.of(context)!.messageInteractionPinTooltip,
                                        () {
                                          setState(() {
                                            widget.message.togglePin();
                                            if (widget.conversation != null) {
                                              widget.conversation!.updateMessage(widget.message);
                                            }
                                            widget.onPinnedMessagesChanged();
                                          });
                                        },
                                        // pin message icon / button color
                                        color: isPinned ? colors.primary : null,
                                      );
                                    },
                                  ),
                                // Upvote Button
                                if (!widget.message.isMine)
                                  _buildIconButton(
                                    isUpvoted ? Icons.thumb_up : Icons.thumb_up_outlined,
                                    AppLocalizations.of(context)!.messageInteractionUpvoteTooltip,
                                    () {
                                      setState(() {
                                        isUpvoted = !isUpvoted;
                                        if (isUpvoted) {
                                          widget.message.upvote();
                                          isDownvoted = false;
                                          sendFeedback(widget.message.id, widget.conversation!.id, "good");
                                        } else {
                                          widget.message.resetRating();
                                        }
                                        if (widget.conversation != null) {
                                          widget.conversation!.updateMessage(widget.message);
                                        }
                                      });
                                    },
                                    color: isUpvoted ? colors.thumbs_up : null,
                                  ),
                                // Downvote Button
                                if (!widget.message.isMine)
                                  _buildIconButton(
                                    isDownvoted ? Icons.thumb_down : Icons.thumb_down_outlined,
                                    AppLocalizations.of(context)!.messageInteractionDownvoteTooltip,
                                    () {
                                      setState(() {
                                        isDownvoted = !isDownvoted;
                                        if (isDownvoted) {
                                          widget.message.downvote();
                                          isUpvoted = false;
                                          sendFeedback(widget.message.id, widget.conversation!.id, "bad");
                                        } else {
                                          widget.message.resetRating();
                                        }
                                        if (widget.conversation != null) {
                                          widget.conversation!.updateMessage(widget.message);
                                        }
                                      });
                                    },
                                    color: isDownvoted ? colors.thumbs_down : null,
                                  ),
                                _buildIconButton(
                                  _isCopied ? Icons.check : Icons.copy,
                                  AppLocalizations.of(context)!.messageInteractionCopyTooltip,
                                  () {
                                    Clipboard.setData(ClipboardData(text: widget.message.content));
                                    setState(() {
                                      _isCopied = true;
                                    });
                                    Future.delayed(const Duration(seconds: 1), () {
                                      if (mounted) {
                                        setState(() {
                                          _isCopied = false;
                                        });
                                      }
                                    });
                                  },
                                  color: _isCopied 
                                      ? colors.thumbs_up 
                                      : (widget.message.isMine
                                        ? colors.whiteVariant
                                        : colors.of(context).whiteVariantOrBlackVariant),
                                ),

                                // Select for Sidebar Button
                                if (!widget.message.isMine && widget.message.sidebarCards != null)
                                  _buildIconButton(
                                    isSelectedForSidebar ? Icons.view_sidebar : Icons.view_sidebar_outlined,
                                    AppLocalizations.of(context)!.messageInteractionSelectForSidebarTooltip,
                                    () {
                                      widget.onMessageSelectedForSidebar(widget.message);
                                    },
                                    color: isSelectedForSidebar ? colors.thumbs_up : null,
                                    count: widget.message.sidebarCards?.length,
                                    badgeColor: botConfig.color,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton(
    IconData icon,
    String tooltip,
    VoidCallback onPressed, {
    Key? key,
    Color? color,
    int? count,
    Color? badgeColor,
  }) {
    // if color is null, use the default color
    Color iconColor = color ?? colors.of(context).whiteVariantOrBlackVariant;

    return IconButton(
      key: key,
      tooltip: tooltip,
      onPressed: () {
        onPressed();
      },
      icon: (count != null && count > 0) ? Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: badgeColor ?? colors.primaryVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        constraints: const BoxConstraints(minHeight: 18),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.white), // white icon inside pill
            const SizedBox(width: 4),
            Text(
              count > 99 ? '99+' : count.toString(),
              style: TextStyle(
                color: Colors.white,
                fontSize: sizes.reactionPillCount,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      )
      : Icon(icon, size: 18, color: iconColor),
    );
  }
}
