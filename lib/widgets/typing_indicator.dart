import 'dart:async';
import 'package:flutter/material.dart';
import 'package:chatu/l10n/app_localizations.dart';
import '../colors.dart' as colors;
import '../textsize.dart' as sizes;
import '../config/bot_config.dart';
import '../config/animation_config.dart';
import 'bot_icon.dart';

/// A typing indicator that mimics the AI actively writing text.
///
/// It renders inside a message-bubble shell (matching the real bot messages)
/// and shows a smooth typewriter animation with a blinking cursor while the
/// response is being fetched.
class TypingIndicator extends StatefulWidget {
  /// The bot whose avatar and colours are shown while loading.
  /// Defaults to [defaultBotConfig] (grey generic bot) when null.
  final BotConfig? botConfig;

  const TypingIndicator({super.key, this.botConfig});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with TickerProviderStateMixin {
  // ── Typewriter state ───────────────────────────────────────────────────
  /// Populated from AppLocalizations in build() so it respects the current
  /// locale. The typewriter always works against the latest copy.
  List<String> _phrases = [
    'Thinking',
    'Searching for an answer',
    'Analyzing your question',
    'Generating a response',
    'Almost there',
  ];

  int _phraseIndex = 0;
  int _charIndex = 0;
  Timer? _typeTimer;
  Timer? _pauseTimer;

  /// ValueNotifier avoids full-widget setState rebuilds for the typing text.
  final ValueNotifier<String> _displayedText = ValueNotifier<String>('');

  // ── Cursor blink ───────────────────────────────────────────────────────
  late final AnimationController _cursorController;

  // ── Dot pulsing animation (subtle thinking dots) ───────────────────────
  late final AnimationController _dotsController;
  /// ValueNotifier avoids full-widget setState rebuilds for the dot count.
  final ValueNotifier<int> _dotCount = ValueNotifier<int>(0);
  Timer? _dotTimer;

  @override
  void initState() {
    super.initState();

    // Blinking cursor
    _cursorController = AnimationController(
      vsync: this,
      duration: AnimationConfig.botTypingCursorBlink,
    )..repeat(reverse: true);

    // Dot pulse for the trailing "..." effect
    _dotsController = AnimationController(
      vsync: this,
      duration: AnimationConfig.botTypingDotsController,
    )..repeat(reverse: true);

    _dotTimer = Timer.periodic(AnimationConfig.botTypingDotsTimer, (_) {
      if (mounted) {
        _dotCount.value = (_dotCount.value + 1) % 4; // cycles 0..3
      }
    });

    _startTyping();
  }

  @override
  void dispose() {
    _typeTimer?.cancel();
    _pauseTimer?.cancel();
    _dotTimer?.cancel();
    _cursorController.dispose();
    _dotsController.dispose();
    _displayedText.dispose();
    _dotCount.dispose();
    super.dispose();
  }

  // ── Typewriter logic ───────────────────────────────────────────────────

  void _startTyping() {
    _charIndex = 0;
    _displayedText.value = '';

    _typeTimer = Timer.periodic(AnimationConfig.botTypingCharDelay, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      // Read phrase on every tick so localized phrases loaded in build() are
      // always used, even for the very first phrase typed on startup.
      //use for animation
      final phrase = _phrases[_phraseIndex];
      if (_charIndex < phrase.length) {
        _charIndex++;
        _displayedText.value = phrase.substring(0, _charIndex);
      } else {
        timer.cancel();
        // Hold for a moment, then erase & switch phrase
        _pauseTimer = Timer(AnimationConfig.botTypingPauseDelay, () {
          if (mounted) _eraseText();
        });
      }
    });
  }

  void _eraseText() {
    _typeTimer = Timer.periodic(AnimationConfig.botTypingEraseDelay, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_charIndex > 0) {
        _charIndex--;
        _displayedText.value = _phrases[_phraseIndex].substring(0, _charIndex);
      } else {
        timer.cancel();
        _phraseIndex = (_phraseIndex + 1) % _phrases.length;
        _startTyping();
      }
    });
  }

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final botConfig = widget.botConfig ?? defaultBotConfig;

    // Keep phrases in sync with the current locale without restarting the
    // animation — just update the list the typewriter reads from.
    final localized = AppLocalizations.of(context)?.typingIndicatorPhrases;
    if (localized != null) {
      _phrases = localized.split('|');
      // Clamp indices in case the new locale has fewer phrases
      if (_phraseIndex >= _phrases.length) _phraseIndex = 0;
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.9,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bot avatar (matches MessageBubble styling)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 16.0),
              child: botConfig.id == 'unknown'
                  ? ClipOval(
                      child: Image.asset(
                        'assets/chatu_animated.gif',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
                    )
                  : CircleAvatar(
                      radius: 20,
                      backgroundColor: botConfig.avatarBackgroundColor ?? botConfig.color,
                      child: BotIcon(
                        icon: botConfig.icon,
                        color: Colors.white,
                        size: botConfig.icon is String ? 40.0 : 30.0,
                      ),
                    ),
            ),
            // Message bubble
            Flexible(
              child: Container(
                margin: const EdgeInsets.symmetric(
                    vertical: 6.0, horizontal: 10.0),
                padding: const EdgeInsets.only(
                    top: 8.0, left: 16.0, right: 16.0, bottom: 12.0),
                decoration: BoxDecoration(
                  color: colors.of(context).messageBackground,
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Bot name
                    Text(
                      botConfig.displayName,
                      style: TextStyle(
                        fontSize: sizes.botName,
                        fontWeight: FontWeight.w700,
                        color: botConfig.color,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Typing text + cursor — only this row rebuilds on tick
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Animated typing text — uses ValueListenableBuilder
                        // to avoid rebuilding the entire widget tree
                        Flexible(
                          child: ValueListenableBuilder<int>(
                            valueListenable: _dotCount,
                            builder: (context, dotCount, _) {
                              final dots = '.' * dotCount;
                              return ValueListenableBuilder<String>(
                                valueListenable: _displayedText,
                                builder: (context, text, _) {
                                  return Text(
                                    '$text$dots',
                                    style: TextStyle(
                                      fontSize: sizes.messageContent,
                                      color: colors.of(context).typingIndicatorText,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        // Blinking cursor
                        FadeTransition(
                          opacity: _cursorController,
                          child: Container(
                            width: 2,
                            height: 20,
                            margin: const EdgeInsets.only(left: 1),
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
          ],
        ),
      ),
    );
  }
}

