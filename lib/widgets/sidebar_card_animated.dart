import 'dart:async';

import 'package:flutter/material.dart';

import '../config/animation_config.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SidebarCardAnimated — staggered swoop-up entrance for each card
// ─────────────────────────────────────────────────────────────────────────────

/// Wraps a sidebar card with a **fade + slide-up** entrance animation.
///
/// Cards are staggered by [index] so they appear one after another. The stagger
/// delay is capped at [AnimationConfig.sidebarCardStaggerMaxClamp] to avoid
/// long waits for messages with many cards.
class SidebarCardAnimated extends StatefulWidget {
  /// Zero-based index used to compute the stagger delay.
  final int index;

  /// The card widget to animate.
  final Widget child;

  const SidebarCardAnimated({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  State<SidebarCardAnimated> createState() => _SidebarCardAnimatedState();
}

class _SidebarCardAnimatedState extends State<SidebarCardAnimated>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _slideAnimation;
  Timer? _staggerTimer;

  /// Cached screen height — avoids repeated [MediaQuery] lookups during the
  /// animation's per-frame [build] calls.
  double _screenHeight = 0;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: AnimationConfig.sidebarCardFadeDuration,
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: AnimationConfig.sidebarCardFadeCurve,
    );

    _slideAnimation = CurvedAnimation(
      parent: _controller,
      curve: AnimationConfig.sidebarCardSlideCurve,
    );

    // Schedule the staggered start after the first frame so we don't
    // trigger animations during the layout phase.
    final staggerDelay = AnimationConfig.sidebarCardStaggerDelay *
        widget.index.clamp(0, AnimationConfig.sidebarCardStaggerMaxClamp);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (staggerDelay == Duration.zero) {
        _controller.forward();
      } else {
        _staggerTimer = Timer(staggerDelay, () {
          if (mounted) _controller.forward();
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenHeight = MediaQuery.of(context).size.height;
  }

  @override
  void dispose() {
    _staggerTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: AnimatedBuilder(
        animation: _slideAnimation,
        builder: (context, child) {
          final double yTranslation =
              (1.0 - _slideAnimation.value) * _screenHeight;
          return Transform.translate(
            offset: Offset(0.0, yTranslation),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
