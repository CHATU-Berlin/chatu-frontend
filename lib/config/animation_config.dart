import 'package:flutter/material.dart';

/// Centralized animation durations, curves, and timings for the application.
class AnimationConfig {
  // ── Message Entry & Scroll (Chat) ──
  static const Duration messageEntryDuration = Duration(milliseconds: 1);
  static const Curve messageEntryCurve = Curves.easeOut;
  static const Duration messageRevealDelay = Duration(milliseconds: 50);
  static const Duration chatScrollDuration = Duration(milliseconds: 50);
  static const Curve chatScrollCurve = Curves.easeOut;

  // ── Typewriter (MessageBubble) ──
  /// The delay target per character during the typewriter animation.
  /// E.g. 10ms delay means roughly 100 characters per second (approx. 1000 words per minute).
  /// Lowering this value makes the text print out faster.
  static const Duration typewriterCharDelay = Duration(milliseconds: 10);

  /// How frequently the typewriter updates its progress and requests a rebuild.
  /// Set to 16ms (60fps) to match the screen's refresh rate for maximum smoothness.
  static const Duration typewriterUpdateInterval = Duration(milliseconds: 16);

  /// The cursor blink rate duration.
  static const Duration typewriterCursorBlink = Duration(milliseconds: 530);

  // ── Typing Indicator (Bot Loading State) ──
  /// Delay per character when the bot typing indicator types localized helper phrases.
  static const Duration botTypingCharDelay = Duration(milliseconds: 10);
  /// The duration to pause on a complete phrase before starting to delete it.
  static const Duration botTypingPauseDelay = Duration(milliseconds: 1800);
  /// Delay per character when erasing the helper phrases in the typing indicator.
  static const Duration botTypingEraseDelay = Duration(milliseconds: 10);
  /// Cursor blink rate in the typing indicator.
  static const Duration botTypingCursorBlink = Duration(milliseconds: 530);
  /// Animation duration of the thinking dots pulse.
  static const Duration botTypingDotsController = Duration(milliseconds: 600);
  /// Timer interval to cycle the number of active dot states (0 to 3 dots).
  static const Duration botTypingDotsTimer = Duration(milliseconds: 500);

  // ── Home Page / Badge Notifications ──
  static const Duration badgeScaleDuration = Duration(milliseconds: 300);
  static const Curve badgeScaleCurve = Curves.easeOutBack;

  // ── Sidebar Cards & Scrolling ──
  static const Duration sidebarScrollDuration = Duration(milliseconds: 300);
  static const Curve sidebarScrollCurve = Curves.easeOut;
  
  static const Duration sidebarCardFadeDuration = Duration(milliseconds: 500);
  static const Curve sidebarCardFadeCurve = Curves.easeOut;
  static const Curve sidebarCardSlideCurve = Curves.easeOutCubic;
  
  /// How far below the final position the card starts (in fraction of parent).
  static const Offset sidebarCardSlideBegin = Offset(0.0, 1.5);
  
  static const Duration sidebarCardStaggerDelay = Duration(milliseconds: 100);
  static const int sidebarCardStaggerMaxClamp = 8;

  static const Duration sidebarCardHoverDuration = Duration(milliseconds: 180);
  static const Curve sidebarCardHoverCurve = Curves.easeOut;

  // ── Onboarding ──
  static const Duration onboardingPulseDuration = Duration(milliseconds: 1200);
  static const Duration onboardingStepDuration = Duration(milliseconds: 400);
  static const Curve onboardingStepCurve = Curves.easeOutCubic;
}
