
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:chatu/l10n/app_localizations.dart';

import '../colors.dart' as colors;
import '../textsize.dart' as sizes;
import '../config/bot_config.dart';
import '../config/animation_config.dart';
import './bot_icon.dart';

/// A full-screen overlay that displays onboarding steps styled as bot message
/// bubbles. Each step is shown one at a time with Skip / Next buttons.
/// It also draws a spotlight mask and a pulsing lightbulb highlighting key features.
class OnboardingOverlay extends StatefulWidget {
  final VoidCallback onComplete;
  final GlobalKey botMentionKey;
  final GlobalKey sidebarIconKey;
  final GlobalKey settingsKey;
  final GlobalKey menuKey;
  final Rect? bookmarkRect;

  const OnboardingOverlay({
    super.key,
    required this.onComplete,
    required this.botMentionKey,
    required this.sidebarIconKey,
    required this.settingsKey,
    required this.menuKey,
    required this.bookmarkRect,
  });

  @override
  State<OnboardingOverlay> createState() => _OnboardingOverlayState();
}

class _OnboardingOverlayState extends State<OnboardingOverlay>
    with TickerProviderStateMixin {
  int _currentStep = 0;
  late AnimationController _animController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: AnimationConfig.onboardingStepDuration,
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: AnimationConfig.onboardingPulseDuration,
    )..repeat(reverse: true);

    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: AnimationConfig.onboardingStepCurve,
    );
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: AnimationConfig.onboardingStepCurve,
    ));

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  /// Whether we're in mobile mode (settings icon hidden, burger menu visible).
  bool _isMobileMode() {
    return widget.settingsKey.currentContext == null &&
        widget.menuKey.currentContext != null;
  }

  static const int _totalSteps = 4;

  /// Returns all step texts (indexed 0-3), using mobile text for step 0 when needed.
  List<String> _getAllStepTexts(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      _isMobileMode() ? l10n.onboardingStep1Mobile : l10n.onboardingStep1,
      l10n.onboardingStep2,
      l10n.onboardingStep3,
      l10n.onboardingStep4,
    ];
  }

  void _goToNextStep() {
    if (_currentStep < _totalSteps - 1) {
      _animController.reverse().then((_) {
        if (mounted) {
          setState(() {
            _currentStep++;
          });
          _animController.forward();
        }
      });
    } else {
      widget.onComplete();
    }
  }

  void _skip() {
    widget.onComplete();
  }

  /// Calculates the screen rectangle of the highlighted widget for the current step.
  /// For step 0, falls back to the burger menu key on mobile.
  Rect? _getTargetRect(int stepIndex) {
    GlobalKey? key;
    if (stepIndex == 0) {
      // Desktop: highlight settings icon; Mobile: highlight burger menu
      key = widget.settingsKey.currentContext != null
          ? widget.settingsKey
          : widget.menuKey;
    } else if (stepIndex == 1) {
      key = widget.botMentionKey;
    } else if (stepIndex == 2) {
      key = widget.sidebarIconKey;
    } else if (stepIndex == 3) {
      return widget.bookmarkRect;
    }

    if (key == null || key.currentContext == null) return null;
    try {
      final RenderBox? renderBox = key.currentContext!.findRenderObject() as RenderBox?;
      if (renderBox == null || !renderBox.hasSize) return null;

      final position = renderBox.localToGlobal(Offset.zero);
      return position & renderBox.size;
    } catch (_) {
      // The element may be inactive (removed from tree but not yet disposed).
      return null;
    }
  }

  /// Builds an inline icon widget for use in RichText
  WidgetSpan _iconSpan(IconData icon, Color color, {double size = 20.0}) {
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.0),
        child: Icon(icon, size: size, color: color),
      ),
    );
  }

  /// Builds the step content — plain Text for step 1, RichText with inline
  /// icons for steps 2 and 3.
  Widget _buildStepContent(
    BuildContext context,
    int step,
    List<String> steps,
    BotConfig botConfig,
  ) {
    final textColor = colors.of(context).whiteOrBlack;
    final textStyle = TextStyle(fontSize: sizes.onboardingText, color: textColor);
    final l10n = AppLocalizations.of(context)!;

    if (step == 1) {
      // Step 2: bot mention — split around @ and ⊕
      final text = l10n.onboardingStep2;
      // Split on @ symbol reference
      final atIndex = text.indexOf('@');
      // Split on ⊕ symbol reference
      final plusIndex = text.indexOf('⊕');

      if (atIndex >= 0 && plusIndex >= 0) {
        final before = text.substring(0, atIndex);
        final between = text.substring(atIndex + 1, plusIndex);
        final after = text.substring(plusIndex + 1);
        return Text.rich(
          TextSpan(
            style: textStyle,
            children: [
              TextSpan(text: before),
              _iconSpan(Icons.alternate_email, botConfig.color),
              TextSpan(text: between),
              _iconSpan(Icons.smart_toy, botConfig.color),
              TextSpan(text: after),
            ],
          ),
        );
      }
      return Text(text, style: textStyle);
    } else if (step == 2) {
      // Step 3: sidebar — replace "das Symbol" / "the icon" with sidebar icon
      final text = l10n.onboardingStep3;
      // Find the sidebar icon keyword
      const candidates = [
        'das Symbol',
        'the icon',
        'Seitenleisten-Symbol',
        'sidebar icon',
        'Seitenleistensymbol',
        'Symbol',
        'icon',
      ];
      String? keyword;
      int keywordIndex = -1;
      for (final candidate in candidates) {
        final idx = text.indexOf(candidate);
        if (idx >= 0) {
          keyword = candidate;
          keywordIndex = idx;
          break;
        }
      }

      if (keyword != null && keywordIndex >= 0) {
        final before = text.substring(0, keywordIndex);
        final after = text.substring(keywordIndex + keyword.length);
        return Text.rich(
          TextSpan(
            style: textStyle,
            children: [
              TextSpan(text: before),
              _iconSpan(Icons.view_sidebar_outlined, botConfig.color),
              TextSpan(text: after),
            ],
          ),
        );
      }
      return Text(text, style: textStyle);
    } else if (step == 3) {
      // Step 4: bookmark — insert bookmark icon before "icon" / "Symbol"
      final text = l10n.onboardingStep4;
      final keywordDe = 'Symbol';
      final keywordEn = 'icon';
      String? keyword;
      int keywordIndex = text.indexOf(keywordDe);
      if (keywordIndex >= 0) {
        keyword = keywordDe;
      } else {
        keywordIndex = text.indexOf(keywordEn);
        if (keywordIndex >= 0) {
          keyword = keywordEn;
        }
      }

      if (keyword != null && keywordIndex >= 0) {
        final before = text.substring(0, keywordIndex);
        final after = text.substring(keywordIndex + keyword.length);
        return Text.rich(
          TextSpan(
            style: textStyle,
            children: [
              TextSpan(text: before),
              _iconSpan(Icons.bookmark_outline, botConfig.color),
              TextSpan(text: ' $keyword'),
              TextSpan(text: after),
            ],
          ),
        );
      }
      return Text(text, style: textStyle);
    }

    // Step 1 (and fallback): plain text
    return Text(steps[step], style: textStyle);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allSteps = _getAllStepTexts(context);
    final isLastStep = _currentStep == _totalSteps - 1;
    final isMobile = _isMobileMode();

    // Use the fallback/default bot config (Chatu profile)
    final botConfig = getBotConfig('chatu');

    // Responsive values for mobile vs desktop
    final screenHeight = MediaQuery.of(context).size.height;
    final cardMaxWidth = isMobile ? double.infinity : 520.0;
    final cardMaxHeight = isMobile
        ? screenHeight * 0.55
        : screenHeight * 0.75;
    final cardHorizontalPadding = isMobile ? 8.0 : 24.0;
    final avatarRadius = isMobile ? 16.0 : 20.0;
    final avatarIconSize = isMobile
        ? (botConfig.icon is String ? 32.0 : 24.0)
        : (botConfig.icon is String ? 40.0 : 30.0);

    final cardChild = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: cardMaxWidth,
        maxHeight: cardMaxHeight,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: cardHorizontalPadding),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bot avatar (same as message bubbles)
            Padding(
              padding: const EdgeInsets.only(top: 4.0),
              child: CircleAvatar(
                radius: avatarRadius,
                backgroundColor: botConfig.avatarBackgroundColor ?? botConfig.color,
                child: BotIcon(
                  icon: botConfig.icon,
                  color: colors.white,
                  size: avatarIconSize,
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Message bubble
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  color: colors.of(context).messageBackground,
                  borderRadius: BorderRadius.circular(16.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 10.0,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bot name label (matching MessageBubble style)
                    Padding(
                      padding: EdgeInsets.only(
                          top: 8.0, left: isMobile ? 12.0 : 16.0, right: isMobile ? 12.0 : 16.0),
                      child: Text(
                        botConfig.displayName,
                        style: TextStyle(
                          fontSize: sizes.botName,
                          fontWeight: FontWeight.w700,
                          color: botConfig.color,
                        ),
                      ),
                    ),
                    // Step text (with inline icons for steps 2 & 3)
                    Flexible(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: EdgeInsets.only(
                              top: 8.0,
                              left: isMobile ? 12.0 : 16.0,
                              right: isMobile ? 12.0 : 16.0,
                              bottom: 4.0),
                          child: _buildStepContent(
                            context, _currentStep, allSteps, botConfig),
                        ),
                      ),
                    ),
                    // Step indicator dots + action buttons in one row
                    Padding(
                      padding: EdgeInsets.all(isMobile ? 8.0 : 12.0),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isCompact = isMobile || constraints.maxWidth < 300;
                          return Row(
                            children: [
                              // Step dots (left side) — wrapped in Flexible to prevent overflow
                              Flexible(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(_totalSteps, (index) {
                                    final isActive = index == _currentStep;
                                    return AnimatedContainer(
                                      duration: AnimationConfig
                                          .onboardingStepDuration,
                                      margin:
                                          const EdgeInsets.only(right: 6.0),
                                      width: isActive ? 20.0 : 8.0,
                                      height: 8.0,
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? botConfig.color
                                            : colors.of(context).onboardingDotInactive,
                                        borderRadius:
                                            BorderRadius.circular(4.0),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                              const Spacer(),
                              // Skip button
                              if (isCompact)
                                IconButton(
                                  onPressed: _skip,
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 20,
                                    color: colors.of(context).whiteVariantOrBlackVariant,
                                  ),
                                  tooltip: l10n.onboardingSkip,
                                  padding: const EdgeInsets.all(8.0),
                                  constraints: const BoxConstraints(),
                                )
                              else
                                TextButton.icon(
                                  onPressed: _skip,
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: colors.of(context).whiteVariantOrBlackVariant,
                                  ),
                                  label: Text(
                                    l10n.onboardingSkip,
                                    style: TextStyle(
                                      color: colors.of(context).whiteVariantOrBlackVariant,
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    padding:
                                        const EdgeInsets.symmetric(
                                            horizontal: 12.0,
                                            vertical: 8.0),
                                  ),
                                ),
                              const SizedBox(width: 4),
                              // Next / Done button
                              if (isCompact)
                                IconButton(
                                  onPressed: _goToNextStep,
                                  icon: Icon(
                                    isLastStep
                                        ? Icons.check_rounded
                                        : Icons.arrow_forward_ios_rounded,
                                    size: 18,
                                    color: colors.white,
                                  ),
                                  tooltip: isLastStep
                                      ? l10n.onboardingDone
                                      : l10n.onboardingNext,
                                  padding: const EdgeInsets.all(8.0),
                                  constraints: const BoxConstraints(),
                                  style: IconButton.styleFrom(
                                    backgroundColor: botConfig.color,
                                  ),
                                )
                              else
                                FilledButton.icon(
                                  onPressed: _goToNextStep,
                                  icon: Icon(
                                    isLastStep
                                        ? Icons.check_rounded
                                        : Icons
                                            .arrow_forward_ios_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    isLastStep
                                        ? l10n.onboardingDone
                                        : l10n.onboardingNext,
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor:
                                        botConfig.color,
                                    foregroundColor: colors.white,
                                    padding:
                                        const EdgeInsets.symmetric(
                                            horizontal: 16.0,
                                            vertical: 8.0),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final targetRect = _getTargetRect(_currentStep);

        // Alignment / positioning of the onboarding card
        final screenSize = MediaQuery.of(context).size;

        // The animated card content (fade + slide)
        final animatedCard = FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: cardChild,
          ),
        );

        // Build the positioned card widget for the Stack
        Widget positionedCardWidget;
        if (_currentStep == 0 && targetRect != null && !isMobile) {
          // Desktop: position card to the right of the settings icon
          final top = (targetRect!.center.dy - 80.0).clamp(12.0, math.max(12.0, screenSize.height - 300.0)).toDouble();
          final left = (targetRect!.right + 16.0).clamp(12.0, math.max(12.0, screenSize.width - 540.0)).toDouble();
          positionedCardWidget = Positioned(
            top: top,
            left: left,
            child: animatedCard,
          );
        } else if (_currentStep == 0 && isMobile) {
          // Mobile: position card below the burger menu, accounting for safe area
          final topInset = MediaQuery.of(context).padding.top;
          positionedCardWidget = Positioned.fill(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(top: topInset + kToolbarHeight + 8.0, left: 8.0, right: 8.0),
                child: animatedCard,
              ),
            ),
          );
        } else if (_currentStep == 1) {
          // Bottom-left area (above input row)
          final bottomPadding = isMobile ? 80.0 : 120.0;
          final horizontalPadding = isMobile ? 8.0 : 12.0;
          positionedCardWidget = Positioned.fill(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomPadding, left: horizontalPadding, right: horizontalPadding),
                child: animatedCard,
              ),
            ),
          );
        } else if (_currentStep == 2) {
          // Top-right area (below header)
          final topInset = isMobile ? MediaQuery.of(context).padding.top : 0.0;
          final horizontalPadding = isMobile ? 8.0 : 12.0;
          positionedCardWidget = Positioned.fill(
            child: Align(
              alignment: isMobile ? Alignment.topLeft : Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.only(top: topInset + kToolbarHeight + 30.0, left: horizontalPadding, right: horizontalPadding),
                child: animatedCard,
              ),
            ),
          );
        } else if (_currentStep == 3) {
          // Bookmark step: position card above input area
          final bottomPadding = isMobile ? 80.0 : 120.0;
          final horizontalPadding = isMobile ? 8.0 : 12.0;
          positionedCardWidget = Positioned.fill(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomPadding, left: horizontalPadding, right: horizontalPadding),
                child: animatedCard,
              ),
            ),
          );
        } else {
          // Fallback: centered
          positionedCardWidget = Positioned.fill(
            child: Center(child: animatedCard),
          );
        }

        return Stack(
          children: [
            // Dark viewport backdrop with spotlight circular mask
            Positioned.fill(
              child: CustomPaint(
                painter: SpotlightPainter(
                  targetRect: targetRect,
                  spotlightGlow: _pulseController.value,
                ),
              ),
            ),
            // Pulsing lightbulb pointing to highlighted element
            if (targetRect != null)
              Positioned(
                left: targetRect.center.dx - 18.0,
                top: _currentStep == 2
                    ? targetRect.bottom + 12.0 // below header button
                    : targetRect.top - 48.0, // above button (settings or bot mention)
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.1),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.withOpacity(0.3 * _pulseController.value),
                        blurRadius: 12.0,
                        spreadRadius: 4.0 * _pulseController.value,
                      ),
                    ],
                  ),
                ),
              ),
            // Fade-in / slide-in transition of the onboarding bubble card
            positionedCardWidget,
          ],
        );
      },
    );
  }
}

/// Custom painter that draws a dark overlay, cuts a transparent circular hole
/// at the highlighted widget using BlendMode.clear to fix Flutter Web HTML renderer
/// rendering bugs, and pulses a glow ring around it.
class SpotlightPainter extends CustomPainter {
  final Rect? targetRect;
  final double spotlightGlow;

  SpotlightPainter({
    required this.targetRect,
    required this.spotlightGlow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (targetRect == null) {
      final paint = Paint()
        ..color = Colors.black.withOpacity(0.65)
        ..style = PaintingStyle.fill;
      canvas.drawRect(Offset.zero & size, paint);
      return;
    }

    // Save a layer to allow clearing areas of the dark background
    canvas.saveLayer(Offset.zero & size, Paint());

    // Draw the dark backdrop
    final backgroundPaint = Paint()
      ..color = Colors.black.withOpacity(0.65)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Offset.zero & size, backgroundPaint);

    // Draw a circular hole over the target widget using BlendMode.clear.
    // This is 100% reliable on Flutter Web HTML renderer (whereas Path.combine fails).
    final targetRadius = (targetRect!.width + targetRect!.height) / 4 + 8.0;
    final targetCenter = targetRect!.center;

    final clearPaint = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.fill;
    canvas.drawCircle(targetCenter, targetRadius, clearPaint);

    // Restore the canvas
    canvas.restore();

    // Glowing border around cutout
    final glowPaint = Paint()
      ..color = Colors.amber.withOpacity(0.3 + 0.3 * spotlightGlow)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0 + 2.0 * spotlightGlow;
    canvas.drawCircle(targetCenter, targetRadius, glowPaint);
  }

  @override
  bool shouldRepaint(covariant SpotlightPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect ||
        oldDelegate.spotlightGlow != spotlightGlow;
  }
}
