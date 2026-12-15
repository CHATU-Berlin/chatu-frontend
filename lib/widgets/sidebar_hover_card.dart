import 'package:flutter/material.dart';

import '../colors.dart' as colors;
import '../config/animation_config.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SidebarHoverCard — subtle glow effect on mouse hover (desktop)
// ─────────────────────────────────────────────────────────────────────────────

/// Adds a subtle glow shadow when the mouse hovers over a card.
///
/// Uses an explicit [AnimationController] driving a [DecoratedBoxTransition]
/// so only the decoration layer repaints — not the card's content subtree.
/// Wrapped in a [RepaintBoundary] for further isolation.
class SidebarHoverCard extends StatefulWidget {
  final Widget child;

  const SidebarHoverCard({super.key, required this.child});

  @override
  State<SidebarHoverCard> createState() => _SidebarHoverCardState();
}

class _SidebarHoverCardState extends State<SidebarHoverCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late DecorationTween _decorationTween;

  /// Whether the tween has been initialised with theme colours.
  bool _tweenReady = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AnimationConfig.sidebarCardHoverDuration,
      vsync: this,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _buildTween(context);
  }

  void _buildTween(BuildContext context) {
    const borderRadius = BorderRadius.all(Radius.circular(14));

    _decorationTween = DecorationTween(
      begin: const BoxDecoration(borderRadius: borderRadius),
      end: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: colors.of(context).sidebarHoverGlow,
            blurRadius: 16,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
    _tweenReady = true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onEnter() => _controller.forward();
  void _onExit() => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    if (!_tweenReady) return widget.child;

    return RepaintBoundary(
      child: MouseRegion(
        onEnter: (_) => _onEnter(),
        onExit: (_) => _onExit(),
        child: DecoratedBoxTransition(
          decoration: _decorationTween.animate(
            CurvedAnimation(
              parent: _controller,
              curve: AnimationConfig.sidebarCardHoverCurve,
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
