library colors;

import 'package:flutter/material.dart';

final primary = Color(0xFFC50E1F);
final primaryVariant = Color(0xFFEA1026);

//tu corporate colors
final tu_red = Color.fromARGB(255, 196, 13, 30);
final tu_dark_grey = Color.fromARGB(255, 67, 67, 67);
final tu_light_grey = Color.fromARGB(255, 178, 178, 178);

// secondary colors
final tu_orange = Color.fromARGB(255, 255, 108, 0);
final tu_blue = Color.fromARGB(255, 31, 144, 204);
final tu_green = Color.fromARGB(255, 73, 203, 64);
final tu_purple = Color.fromARGB(255, 144, 19, 254);

// color variations to compliment the TU corporate colors
final dark_grey = Color.fromARGB(255, 29, 34, 43);
final lightest_grey = Color.fromARGB(255, 248, 250, 252); //Color(0xFFF8FAFC);
final lightGrey = Color.fromARGB(255,238,242,246);
final lighter_grey = Color.fromARGB(255, 245, 247, 250);
final grey = Color.fromARGB(255, 76, 76, 76);
final deep_red = Color.fromARGB(255, 196, 11, 25);
final light_red = Color.fromARGB(255, 253, 236, 238);
final light_grey_blue = Color(0xFFE7EDF4);
final jetBlack = Color(0xFF2B3340); // rgb(43, 51, 64);

final white = Colors.white;
final black = Colors.black;
final whiteVariant = Colors.white70;
final blackVariant = Colors.black54;
final offWhite = Color(0xFFF1F1F1);

final thumbs_up = Color.fromARGB(255, 130, 182, 127);
final thumbs_down = primary;

//background of left sidebars
final backgroundLightTheme = lighter_grey;
final backgroundDarkTheme = dark_grey;

// Header gradients
final headerGradientLight = LinearGradient(
  colors: [backgroundLightTheme, tu_red],
  stops: [0.2, 1.0],
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
);
final headerGradientDark = LinearGradient(
  colors: [backgroundDarkTheme, tu_red],
  stops: [0.2, 1.0],
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
);

//background of right sidebars
final sidebarCardBackgroundLightTheme = whiteVariant;
final sidebarCardBackgroundDarkTheme = white.withOpacity(0.05);
final sidebarCardBorderLightTheme = black.withOpacity(0.06);
final sidebarCardBorderDarkTheme = white.withOpacity(0.1);

// Sidebar Header Button
final sidebarTableButtonGradient = LinearGradient(
  colors: [tu_red, tu_red.withOpacity(0.8)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
final sidebarTableButtonShadow = tu_red.withOpacity(0.20);
final sidebarTableButtonMaterialColor = Colors.transparent;
final sidebarTableButtonTextColor = white;

// Sidebar Empty State
final sidebarEmptyBackgroundLightTheme = tu_red.withOpacity(0.04);
final sidebarEmptyBackgroundDarkTheme = white.withOpacity(0.04);
final sidebarEmptyTextLightTheme = tu_dark_grey.withOpacity(0.40);
final sidebarEmptyTextDarkTheme = white.withOpacity(0.35);

// Sidebar Cards
final sidebarCardBgLightTheme = white;
final sidebarCardBgDarkTheme = white.withOpacity(0.05);
final sidebarCardBorderColorLightTheme = black.withOpacity(0.06);
final sidebarCardBorderColorDarkTheme = white.withOpacity(0.08);
final sidebarCardShadowLightTheme = black.withOpacity(0.04);
final sidebarCardShadowDarkTheme = black.withOpacity(0.20);
final sidebarCardTextLightTheme = tu_dark_grey;
final sidebarCardTextDarkTheme = white.withOpacity(0.80);

// Sidebar URL Chip
final sidebarUrlChipBackgroundLightTheme = tu_blue.withOpacity(0.08);
final sidebarUrlChipBackgroundDarkTheme = tu_blue.withOpacity(0.15);
final sidebarUrlChipTextColor = tu_blue;

// Sidebar Image Placeholder
final sidebarImagePlaceholderBgLightTheme = grey.withOpacity(0.08);
final sidebarImagePlaceholderBgDarkTheme = white.withOpacity(0.04);
final sidebarImagePlaceholderIconLightTheme = black;
final sidebarImagePlaceholderIconDarkTheme = white;

// Sidebar Hover Glow
final sidebarHoverGlowLightTheme = tu_red.withOpacity(0.08);
final sidebarHoverGlowDarkTheme = white.withOpacity(0.06);

// sidebar unread links button 
final sidebarUnreadLinks = tu_green;

// Table detail view / Tabellendetailansicht
final tableTextLightTheme = sidebarCardTextLightTheme;
final tableTextDarkTheme = sidebarCardTextDarkTheme;
final tableBackgroundLightTheme = white;
final tableBackgroundDarkTheme = dark_grey;
final tableBorderLightTheme = sidebarCardBorderColorLightTheme;
final tableBorderDarkTheme = sidebarCardBorderColorDarkTheme;

// Pills Colors
final pillsShadowLight = tu_dark_grey;
final pillsShadowDark = black;

final pillsLightTheme = light_grey_blue;
final pillsLightText = tu_dark_grey;

final pillsLightThemeActive = light_red;
final pillsLightTextActive = tu_red;

final pillsDarkTheme = jetBlack;
final pillsDarkText = offWhite;

final pillsDarkThemeActive = deep_red;
final pillsDarkTextActive = white;

//message colors
final messageBackgroundLightTheme = lightest_grey;
final messageBackgroundDarkTheme = dark_grey;

// Quote colors
final quoteBackgroundLightTheme = lightest_grey;
final quoteBackgroundDarkTheme = dark_grey;

// Language segment button text colors
final languageSegmentDarkTheme = Color(0xFFFFB3AD);
final languageSegmentLightTheme = Color(0xFF904A45);

// Badge shadow color
final badgeShadowColor = const Color.fromRGBO(0, 0, 0, 0.2);

// Fallback link color
final linkColor = Colors.blue;


abstract class ThemeColors {
  const ThemeColors();

  Color get background;
  Gradient get headerGradient;
  Color get sidebarCardBackground;
  Color get sidebarCardBorder;
  Color get sidebarEmptyBackground;
  Color get sidebarEmptyText;
  Color get sidebarCardBg;
  Color get sidebarCardBorderColor;
  Color get sidebarCardShadow;
  Color get sidebarCardText;
  Color get sidebarUrlChipBackground;
  Color get sidebarImagePlaceholderBg;
  Color get sidebarImagePlaceholderIcon;
  Color get sidebarHoverGlow;
  Color get tableText;
  Color get tableBackground;
  Color get tableBorder;
  Color get pillsBg;
  Color get pillsText;
  Color get pillsBgActive;
  Color get pillsTextActive;
  Color get pillsShadow;
  Color get messageBackground;
  Color get quoteBackground;
  Color get languageSegmentText;

  // Other common theme-aware helper colors
  Color get whiteOrBlack;
  Color get blackOrWhite;
  Color get whiteVariantOrBlackVariant;
  Color get blackVariantOrWhiteVariant;
  Color get primaryOrPrimaryVariant;
  Color get blockquoteBg;
  Color get codeblockBg;
  Color get typingIndicatorText;
  Color get newConversationButtonBg;
  Color get menuBg;
  Color get menuShadow;
  Color get whiteOrTuDarkGrey;
  Color get mentionItemHighlight;
  Color get onboardingDotInactive;
}

class LightMode extends ThemeColors {
  const LightMode();

  @override Color get background => backgroundLightTheme;
  @override Gradient get headerGradient => headerGradientLight;
  @override Color get sidebarCardBackground => sidebarCardBackgroundLightTheme;
  @override Color get sidebarCardBorder => sidebarCardBorderLightTheme;
  @override Color get sidebarEmptyBackground => sidebarEmptyBackgroundLightTheme;
  @override Color get sidebarEmptyText => sidebarEmptyTextLightTheme;
  @override Color get sidebarCardBg => sidebarCardBgLightTheme;
  @override Color get sidebarCardBorderColor => sidebarCardBorderColorLightTheme;
  @override Color get sidebarCardShadow => sidebarCardShadowLightTheme;
  @override Color get sidebarCardText => sidebarCardTextLightTheme;
  @override Color get sidebarUrlChipBackground => sidebarUrlChipBackgroundLightTheme;
  @override Color get sidebarImagePlaceholderBg => sidebarImagePlaceholderBgLightTheme;
  @override Color get sidebarImagePlaceholderIcon => sidebarImagePlaceholderIconLightTheme;
  @override Color get sidebarHoverGlow => sidebarHoverGlowLightTheme;
  @override Color get tableText => tableTextLightTheme;
  @override Color get tableBackground => tableBackgroundLightTheme;
  @override Color get tableBorder => tableBorderLightTheme;
  @override Color get pillsBg => pillsLightTheme;
  @override Color get pillsText => pillsLightText;
  @override Color get pillsBgActive => pillsLightThemeActive;
  @override Color get pillsTextActive => pillsLightTextActive;
  @override Color get pillsShadow => pillsShadowLight;
  @override Color get messageBackground => messageBackgroundLightTheme;
  @override Color get quoteBackground => quoteBackgroundLightTheme;
  @override Color get languageSegmentText => languageSegmentLightTheme;

  @override Color get whiteOrBlack => black;
  @override Color get blackOrWhite => white;
  @override Color get whiteVariantOrBlackVariant => blackVariant;
  @override Color get blackVariantOrWhiteVariant => whiteVariant;
  @override Color get primaryOrPrimaryVariant => primary;
  @override Color get blockquoteBg => black.withOpacity(0.05);
  @override Color get codeblockBg => black.withOpacity(0.05);
  @override Color get typingIndicatorText => black.withValues(alpha: 0.4);
  @override Color get newConversationButtonBg => backgroundLightTheme;
  @override Color get menuBg => white;
  @override Color get menuShadow => black.withValues(alpha: 0.15);
  @override Color get whiteOrTuDarkGrey => tu_dark_grey;
  @override Color get mentionItemHighlight => lightest_grey;
  @override Color get onboardingDotInactive => black.withOpacity(0.15);
}

class DarkMode extends ThemeColors {
  const DarkMode();

  @override Color get background => backgroundDarkTheme;
  @override Gradient get headerGradient => headerGradientDark;
  @override Color get sidebarCardBackground => sidebarCardBackgroundDarkTheme;
  @override Color get sidebarCardBorder => sidebarCardBorderDarkTheme;
  @override Color get sidebarEmptyBackground => sidebarEmptyBackgroundDarkTheme;
  @override Color get sidebarEmptyText => sidebarEmptyTextDarkTheme;
  @override Color get sidebarCardBg => sidebarCardBgDarkTheme;
  @override Color get sidebarCardBorderColor => sidebarCardBorderColorDarkTheme;
  @override Color get sidebarCardShadow => sidebarCardShadowDarkTheme;
  @override Color get sidebarCardText => sidebarCardTextDarkTheme;
  @override Color get sidebarUrlChipBackground => sidebarUrlChipBackgroundDarkTheme;
  @override Color get sidebarImagePlaceholderBg => sidebarImagePlaceholderBgDarkTheme;
  @override Color get sidebarImagePlaceholderIcon => sidebarImagePlaceholderIconDarkTheme;
  @override Color get sidebarHoverGlow => sidebarHoverGlowDarkTheme;
  @override Color get tableText => tableTextDarkTheme;
  @override Color get tableBackground => tableBackgroundDarkTheme;
  @override Color get tableBorder => tableBorderDarkTheme;
  @override Color get pillsBg => pillsDarkTheme;
  @override Color get pillsText => pillsDarkText;
  @override Color get pillsBgActive => pillsDarkThemeActive;
  @override Color get pillsTextActive => pillsDarkTextActive;
  @override Color get pillsShadow => pillsShadowDark;
  @override Color get messageBackground => messageBackgroundDarkTheme;
  @override Color get quoteBackground => quoteBackgroundDarkTheme;
  @override Color get languageSegmentText => languageSegmentDarkTheme;

  @override Color get whiteOrBlack => white;
  @override Color get blackOrWhite => black;
  @override Color get whiteVariantOrBlackVariant => whiteVariant;
  @override Color get blackVariantOrWhiteVariant => blackVariant;
  @override Color get primaryOrPrimaryVariant => primaryVariant;
  @override Color get blockquoteBg => white.withOpacity(0.05);
  @override Color get codeblockBg => black.withOpacity(0.3);
  @override Color get typingIndicatorText => white.withValues(alpha: 0.5);
  @override Color get newConversationButtonBg => black;
  @override Color get menuBg => dark_grey;
  @override Color get menuShadow => black.withValues(alpha: 0.4);
  @override Color get whiteOrTuDarkGrey => white;
  @override Color get mentionItemHighlight => white.withValues(alpha: 0.08);
  @override Color get onboardingDotInactive => white.withOpacity(0.2);
}

ThemeColors of(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark ? const DarkMode() : const LightMode();
}