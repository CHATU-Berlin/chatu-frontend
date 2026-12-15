import 'package:flutter/material.dart';
import '../models/button.dart';
import '../colors.dart' as colors;
import '../textsize.dart' as sizes;
import 'sidebar.dart';

class ButtonResponseWidget extends StatelessWidget {
  final String messageId;
  final List<Button> buttons;
  final Function(Button) onButtonClick;
  final int? selectedIndex;
  final bool isExpanded;
  final VoidCallback onExpandToggle;
  /// When provided, the active (selected) pill uses this as its background color.
  final Color? activeColor;

  const ButtonResponseWidget({
    super.key,
    required this.messageId,
    required this.buttons,
    required this.onButtonClick,
    required this.selectedIndex,
    required this.isExpanded,
    required this.onExpandToggle,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {

    // Build the list of pill widgets to show
    final List<Widget> pillWidgets = [];

    if (selectedIndex == null) {
      // No pill selected yet — show all pills horizontally
      for (int i = 0; i < buttons.length; i++) {
        pillWidgets.add(_buildPill(
          context,
          buttons[i],
          i,
          isActive: false,
        ));
      }
    } else {
      // A pill has been selected — show the active pill + "..." toggle
      pillWidgets.add(_buildPill(
        context,
        buttons[selectedIndex!],
        selectedIndex!,
        isActive: true,
      ));

      // Show the remaining pills if expanded
      if (isExpanded) {
        for (int i = 0; i < buttons.length; i++) {
          if (i == selectedIndex) continue;
          pillWidgets.add(_buildPill(
            context,
            buttons[i],
            i,
            isActive: false,
          ));
        }
      }

      // "..." / "x" pill to reveal/hide the other pills. Placed at the end.
      if (buttons.length > 1) {
        pillWidgets.add(_buildDotsPill(context));
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Wrap(
        direction: Axis.horizontal,
        spacing: 8.0,
        runSpacing: 8.0,
        children: pillWidgets,
      ),
    );
  }

  Widget _buildPill(
    BuildContext context,
    Button button,
    int index, {
    required bool isActive,
  }) {

    final ButtonStyle style;
    if (isActive) {
      final bgColor = activeColor ?? colors.of(context).pillsBgActive;
      // Choose a readable foreground: white on dark backgrounds, black on light
      final fgColor = activeColor != null
          ? (activeColor == colors.tu_light_grey
              ? colors.white
              : (ThemeData.estimateBrightnessForColor(bgColor) == Brightness.dark ? colors.white : colors.black))
          : colors.of(context).pillsTextActive;
      style = ElevatedButton.styleFrom(
        foregroundColor: fgColor,
        backgroundColor: bgColor,
        side: BorderSide.none,
        elevation: 3,
        shadowColor: colors.of(context).pillsShadow,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: TextStyle(fontSize: sizes.pillButtonText, fontWeight: FontWeight.w900),
      );
    } else {
      style = ElevatedButton.styleFrom(
        foregroundColor: colors.of(context).pillsText,
        backgroundColor: colors.of(context).pillsBg,
        side: BorderSide.none,
        elevation: 3,
        shadowColor: colors.of(context).pillsShadow,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: TextStyle(fontSize: sizes.pillButtonText, fontWeight: FontWeight.w900),
      );
    }

    Widget buttonWidget = MouseRegion(
      onEnter: (_) {
        RightSidebar.scrollNotifier.value = SidebarScrollEvent(messageId, index);
      },
      onExit: (_) {
        RightSidebar.scrollNotifier.value = null;
      },
      child: ElevatedButton(
        style: style,
        onPressed: () => onButtonClick(button),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                button.title,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      child: Tooltip(
        message: button.title,
        preferBelow: true,
        child: buttonWidget,
      ),
    );
  }

  Widget _buildDotsPill(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          foregroundColor: colors.of(context).pillsText,
          backgroundColor: colors.of(context).pillsBg,
          side: BorderSide.none,
          elevation: 3,
          shadowColor: colors.of(context).pillsShadow,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: TextStyle(fontSize: sizes.pillButtonText, fontWeight: FontWeight.w900),
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
        ),
        onPressed: onExpandToggle,
        child: Text(isExpanded ? '✕' : '...'),
      ),
    );
  }
}
