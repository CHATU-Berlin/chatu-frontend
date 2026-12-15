import 'package:flutter/material.dart';

import '../config/bot_config.dart';
import '../widgets/menu_item.dart';
import '../colors.dart' as colors;
import '../textsize.dart' as sizes;
import './bot_icon.dart';

/// A dropdown overlay that displays a filtered list of bots for inline
/// mention selection (triggered by typing `@` in the chat input).
///
/// Supports keyboard navigation (↑ ↓ Enter), mouse clicks, and touch taps.
class BotMentionOverlay extends StatelessWidget {
  /// All bot items available for selection.
  final List<MenuItem> items;

  /// Index of the currently keyboard-highlighted item.
  final int highlightedIndex;

  /// Called when the user selects an item (Enter, click, or tap).
  final ValueChanged<MenuItem> onSelected;

  /// The [LayerLink] that anchors this overlay to the input field.
  final LayerLink layerLink;

  /// Width to match the input field.
  final double targetWidth;

  /// Called when a user hovers over an item.
  final ValueChanged<int>? onHover;

  const BotMentionOverlay({
    super.key,
    required this.items,
    required this.highlightedIndex,
    required this.onSelected,
    required this.layerLink,
    required this.targetWidth,
    this.onHover,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final screenWidth = MediaQuery.of(context).size.width;

    // ── Responsive breakpoints ──────────────────────────────────────────
    // compact  : < 600  (phones)
    // medium   : 600–900 (tablets / small desktop)
    // expanded : > 900  (desktop)
    final bool isCompact = screenWidth < 600;
    final bool isMedium = screenWidth >= 600 && screenWidth <= 900;

    final double itemHPad = isCompact ? 10 : (isMedium ? 12 : 14);
    final double itemVPad = isCompact ? 8 : 10;
    final double iconSize = isCompact ? 18 : 22;
    final double accentBarWidth = isCompact ? 3 : 4;
    final double accentBarHeight = isCompact ? 22 : 28;
    final double titleFontSize = isCompact ? sizes.botMentionTitleCompact : sizes.botMentionTitleNormal;
    final double subtitleFontSize = isCompact ? sizes.botMentionSubtitleCompact : sizes.botMentionSubtitleNormal;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double maxOverlayHeight = screenHeight * 2 / 3;
    // Ensure width never exceeds the visible window
    final double clampedWidth = targetWidth.clamp(0, screenWidth - 16);
    final double borderRadius = isCompact ? 10 : 12;
    final double gapAfterBar = isCompact ? 8 : 10;
    final double gapAfterIcon = isCompact ? 8 : 10;

    return Positioned(
      child: CompositedTransformFollower(
        link: layerLink,
        showWhenUnlinked: false,
        // Place the overlay above the input field
        followerAnchor: Alignment.bottomLeft,
        targetAnchor: Alignment.topLeft,
        offset: const Offset(0, -4),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: clampedWidth,
            maxHeight: maxOverlayHeight,
          ),
          child: IntrinsicWidth(
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(borderRadius),
              color: colors.of(context).menuBg,
              shadowColor: colors.of(context).menuShadow,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(borderRadius),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: items.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      final isHighlighted = index == highlightedIndex;
                      // Derive display name from BotConfig
                      final botId = item.value.replaceFirst('@', '');
                      final config = getBotConfig(botId);

                      return Semantics(
                        label: 'Select bot ${config.displayName}',
                        button: true,
                        child: InkWell(
                          onTap: () => onSelected(item),
                          onHover: (isHovering) {
                            if (isHovering && onHover != null) {
                              onHover!(index);
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.only(
                              left: itemHPad + 4,
                              right: itemHPad + 16, // Extra breathing room on the right
                              top: itemVPad,
                              bottom: itemVPad,
                            ),
                            decoration: BoxDecoration(
                              color: isHighlighted
                                  ? colors.of(context).mentionItemHighlight
                                  : Colors.transparent,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Color accent bar
                                Container(
                                  width: accentBarWidth,
                                  height: accentBarHeight,
                                  decoration: BoxDecoration(
                                    color: config.color,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                SizedBox(width: gapAfterBar),
                                // Bot icon
                                BotIcon(
                                  icon: config.icon,
                                  size: iconSize,
                                  color: config.color,
                                ),
                                SizedBox(width: gapAfterIcon),
                                // Display name (+ id on non-compact screens)
                                Flexible(
                                  child: isCompact
                                      // Compact: single line — name with @id inline
                                      ? Text(
                                          '${config.displayName}  ${item.value}',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: titleFontSize,
                                            color: colors.of(context).whiteOrTuDarkGrey,
                                          ),
                                        )
                                      // Medium / Expanded: two-line layout
                                      : Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              config.displayName,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: titleFontSize,
                                                color: colors.of(context).whiteOrTuDarkGrey,
                                              ),
                                            ),
                                            Text(
                                              item.value,
                                              style: TextStyle(
                                                fontSize: subtitleFontSize,
                                                color: colors.of(context).whiteOrTuDarkGrey.withValues(alpha: 0.5),
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
