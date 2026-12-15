import 'package:flutter/material.dart';
import 'package:chatu/l10n/app_localizations.dart';

import '../services/storage_service.dart';
import '../services/conversation_repository.dart';
import '../screens/single_choice_language.dart';
import '../screens/single_choice_theme.dart';

class SettingsModal extends StatefulWidget {
  final String currentTheme;
  final String currentLocale;
  final Function(String) setTheme;
  final Function(String) setLanguage;
  final Function deleteAllMessagesAndSettings;
  final VoidCallback? onShowOnboarding;

  const SettingsModal({super.key, 
    required this.currentTheme,
    required this.currentLocale,
    required this.setTheme,
    required this.setLanguage,
    required this.deleteAllMessagesAndSettings,
    this.onShowOnboarding,
  });

  @override
  _SettingsModalState createState() => _SettingsModalState();
}

class _SettingsModalState extends State<SettingsModal> {
  late String _localLanguageCode;  // Local state for tracking changes
  List<bool> isSelected = [true, false, false]; // Default selection for demonstration

  @override
  void initState() {
    super.initState();
    _localLanguageCode = widget.currentLocale;  // Initialize local state
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.settings),
          SizedBox(width: 10),
          Text(AppLocalizations.of(context)!.settings),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(Icons.contrast),
            title: Text(AppLocalizations.of(context)!.theme),
            subtitle: SingleChoiceTheme(
              currentTheme: widget.currentTheme,
              setTheme: widget.setTheme,
            ),
          ),
          ListTile(
            leading: Icon(Icons.language),
            title: Text(AppLocalizations.of(context)!.language),
            subtitle: SingleChoiceLanguage(
              currentLocale: widget.currentLocale,
              setLanguage: widget.setLanguage,
            ),
          ),
          if (widget.onShowOnboarding != null)
            ListTile(
              leading: Icon(Icons.school_outlined),
              title: Text(AppLocalizations.of(context)!.onboardingShow),
              subtitle: Text(AppLocalizations.of(context)!.onboardingShowSubtitle),
              onTap: () {
                Navigator.of(context).pop();
                widget.onShowOnboarding!();
              },
            ),
          Divider(),
          ListTile(
            leading: Icon(Icons.file_download),
            title: Text(AppLocalizations.of(context)!.exportConversations),
            subtitle: Text(AppLocalizations.of(context)!.exportConversationsSubtitle),
            onTap: () async {
              final repository = await ConversationRepository.create();
              await repository.saveJsonToFile();

              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(AppLocalizations.of(context)!.exportConversationsSuccess)),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.delete_forever, color: Colors.red),
            title: Text(AppLocalizations.of(context)!.deleteEverything),
            subtitle: Text(AppLocalizations.of(context)!.deleteEverythingSubtitle),
            onTap: () {
              Navigator.of(context).pop();
              _showDeleteConfirmation(context);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context)!.close),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.confirmDeletion),
          content: Text(AppLocalizations.of(context)!.confirmDeletionContent),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.deleteAllMessagesAndSettings();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text(AppLocalizations.of(context)!.delete),
            ),
          ],
        );
      },
    );
  }
}
