import 'package:flutter/material.dart';
import 'package:chatu/l10n/app_localizations.dart';
import '../textsize.dart' as sizes;
import '../colors.dart' as colors;

class SingleChoiceLanguage extends StatefulWidget {
  final String currentLocale;
  final Function(String) setLanguage;

  const SingleChoiceLanguage({
    super.key,
    required this.currentLocale,
    required this.setLanguage,
  });

  @override
  State<SingleChoiceLanguage> createState() => _SingleChoiceLanguageState();
}

class _SingleChoiceLanguageState extends State<SingleChoiceLanguage> {
  String selection = 'system';

  @override
  void initState() {
    super.initState();
    selection = widget.currentLocale;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return SegmentedButton<String>(
      segments: <ButtonSegment<String>>[
        if (width > 600)
          ButtonSegment<String>(
              value: 'system',
              label: Text(AppLocalizations.of(context)!.system),
          ),
        if (width > 600)
          ButtonSegment<String>(
              value: 'de',
              label: Text(AppLocalizations.of(context)!.de),
              icon: Text.rich(
                TextSpan(
                  text: 'DE',
                  style: TextStyle(fontSize: sizes.languageSegmentText, fontWeight: FontWeight.bold, color: colors.of(context).languageSegmentText),
                ),
              ),
          ),
        if (width > 600)
          ButtonSegment<String>(
              value: 'en',
              label: Text(AppLocalizations.of(context)!.en),
              icon: Text.rich(
                TextSpan(
                  text: 'EN',
                  style: TextStyle(fontSize: sizes.languageSegmentText, fontWeight: FontWeight.bold, color: colors.of(context).languageSegmentText),
                ),
              ),
          ),
        if (width <= 600)
          ButtonSegment<String>(
              value: 'system',
              icon: Icon(Icons.translate)
          ),
        if (width <= 600)
          ButtonSegment<String>(
              value: 'de',
              icon: Text.rich(
                TextSpan(
                  text: 'DE',
                  style: TextStyle(fontSize: sizes.languageSegmentText, fontWeight: FontWeight.bold, color: colors.of(context).languageSegmentText),
                ),
              ),
          ),
        if (width <= 600)
          ButtonSegment<String>(
              value: 'en',
              icon: Text.rich(
                TextSpan(
                  text: 'EN',
                  style: TextStyle(fontSize: sizes.languageSegmentText, fontWeight: FontWeight.bold, color: colors.of(context).languageSegmentText),
                ),
              ),
          ),
      ],
      selected: <String>{selection},
      onSelectionChanged: (newSelection) {
        setState(() {
          selection = newSelection.first;
          widget.setLanguage(selection);
        });
      },
    );
  }
}
