import 'package:flutter/material.dart';
import 'package:chatu/l10n/app_localizations.dart';

class SingleChoiceTheme extends StatefulWidget {
  final String currentTheme;
  final Function(String) setTheme;

  const SingleChoiceTheme({
    super.key,
    required this.currentTheme,
    required this.setTheme,
  });

  @override
  State<SingleChoiceTheme> createState() => _SingleChoiceThemeState();
}

class _SingleChoiceThemeState extends State<SingleChoiceTheme> {
  String selection = "system";

  @override
  void initState() {
    super.initState();
    selection = widget.currentTheme;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return SegmentedButton<String>(
      segments: <ButtonSegment<String>>[
        if (width > 600)
          ButtonSegment<String>(
              value: "system",
              label: Text(AppLocalizations.of(context)!.system),
              icon: Icon(Icons.brightness_auto)),
        if (width > 600)
          ButtonSegment<String>(
              value: "light",
              label: Text(AppLocalizations.of(context)!.themeLight),
              icon: Icon(Icons.light_mode)),
        if (width > 600)
          ButtonSegment<String>(
              value: "dark",
              label: Text(AppLocalizations.of(context)!.themeDark),
              icon: Icon(Icons.dark_mode)),
        if (width <= 600)
          ButtonSegment<String>(
              value: "system",
              icon: Icon(Icons.brightness_auto)),
        if (width <= 600)
          ButtonSegment<String>(
              value: "light",
              icon: Icon(Icons.light_mode)),
        if (width <= 600)
          ButtonSegment<String>(
              value: "dark",
              icon: Icon(Icons.dark_mode)),
      ],
      selected: <String>{selection},
      onSelectionChanged: (newSelection) {
        setState(() {
          selection = newSelection.first;
          widget.setTheme(selection);
        });
      },
    );
  }
}
