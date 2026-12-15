import 'package:flutter/material.dart';
import 'package:chatu/l10n/app_localizations.dart';

import '../config/bot_config.dart';
import '../widgets/menu_item.dart';
import '../colors.dart' as colors;
import '../textsize.dart' as sizes;
import './bot_icon.dart';

class IconButtonDropdownChips extends StatefulWidget {
  final Function(String) addItem;
  final List<MenuItem> allItems;
  final List<MenuItem> selectedItems;

  const IconButtonDropdownChips({
    super.key,
    required this.addItem,
    required this.allItems,
    required this.selectedItems,
  });

  @override
  State<IconButtonDropdownChips> createState() => _IconButtonDropdownChipsState();
}

class _IconButtonDropdownChipsState extends State<IconButtonDropdownChips> {
  @override
  Widget build(BuildContext context) {
    final availableItems = widget.allItems.where((item) => !widget.selectedItems.contains(item)).toList();
    final screenWidth = MediaQuery.of(context).size.width;

    // ── Responsive breakpoints ──────────────────────────────────────────
    final bool isCompact = screenWidth < 600;

    final double iconSize = isCompact ? 18 : 22;
    final double accentBarWidth = isCompact ? 3 : 4;
    final double accentBarHeight = isCompact ? 22 : 28;
    final double titleFontSize = isCompact ? sizes.botMentionTitleCompact : sizes.botMentionTitleNormal;
    final double subtitleFontSize = isCompact ? sizes.botMentionSubtitleCompact : sizes.botMentionSubtitleNormal;
    final double borderRadius = isCompact ? 10 : 12;
    final double gapAfterBar = isCompact ? 8 : 10;
    final double gapAfterIcon = isCompact ? 8 : 10;

    // Calculate approximate menu height to open it above the button
    // Each item is approx 48-52px tall (28px content + 16px padding + 8px menu padding)
    final double approximateItemHeight = 52.0;
    final double approximateMenuHeight = (availableItems.length * approximateItemHeight) + 16.0;

    return PopupMenuButton<String>(
      tooltip: AppLocalizations.of(context)!.mentionBotTooltip,
      icon: const Icon(Icons.smart_toy),
      iconColor: colors.primary,
      onSelected: widget.addItem,
      offset: Offset(0, -approximateMenuHeight),
      color: colors.of(context).menuBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      elevation: 8,
      itemBuilder: (context) => availableItems
          .map(
            (item) {
              final botId = item.value.replaceFirst('@', '');
              final config = getBotConfig(botId);

              return PopupMenuItem<String>(
                value: item.value,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                              crossAxisAlignment: CrossAxisAlignment.start,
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
              );
            },
          )
          .toList(),
    );
  }
}
