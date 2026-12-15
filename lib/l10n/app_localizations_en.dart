// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get accept => 'Accept';

  @override
  String get bookmarkedMessages => 'Saved messages';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get confirmDeletion => 'Confirm Deletion';

  @override
  String get confirmDeletionContent => 'Are you sure you want to delete all data? This cannot be undone.';

  @override
  String get de => 'Deutsch';

  @override
  String get delete => 'Delete';

  @override
  String get deleteEverything => 'Delete everything';

  @override
  String get deleteEverythingSubtitle => 'Delete all data including conversations';

  @override
  String get en => 'English';

  @override
  String get exportConversations => 'Export conversations';

  @override
  String get exportConversationsSubtitle => 'Download all messages as a JSON file';

  @override
  String get exportConversationsSuccess => 'Exported conversations successfully';

  @override
  String get imprint => 'Imprint';

  @override
  String get imprintContent => 'Contact the organisation hosting this CHATU instance for its operator details.';

  @override
  String get language => 'Language';

  @override
  String get mentionBotTooltip => 'Mention bot';

  @override
  String get messageInteractionCopySnackbar => 'Message copied to clipboard.';

  @override
  String get messageInteractionCopyTooltip => 'Copy message';

  @override
  String get messageInteractionDownvoteSnackbar => 'Message downvoted. Thank you for your feedback!';

  @override
  String get messageInteractionDownvoteTooltip => 'Downvote message';

  @override
  String get messageInteractionPinSnackbar => 'Message bookmarked!';

  @override
  String get messageInteractionPinTooltip => 'Bookmark message';

  @override
  String get messageInteractionUnpinSnackbar => 'Message removed from bookmarks!';

  @override
  String get messageInteractionUnpinTooltip => 'Unbookmark message';

  @override
  String get messageInteractionUpvoteSnackbar => 'Message upvoted. Thank you for your feedback!';

  @override
  String get messageInteractionUpvoteTooltip => 'Upvote message';

  @override
  String get messageInteractionSelectForSidebarTooltip => 'Show details in sidebar';

  @override
  String get sidebarPlaceholder => 'Select a message to show its details';

  @override
  String get messageToChatu => 'Message to CHATU';

  @override
  String get newConversation => 'New Conversation';

  @override
  String get newName => 'New name';

  @override
  String get onboardingDone => 'Let\'s go';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingStep1 => 'Welcome to CHATU! I will show you the most important information. Don\'t worry, you don\'t have to remember everything, you can restart me at any time in the settings!';

  @override
  String get onboardingStep1Mobile => 'Welcome to CHATU! I will show you the most important information. Don\'t worry, you don\'t have to remember everything. You can find the settings and restart this guide via the ☰ menu.';

  @override
  String get onboardingStep2 => 'You can address different bots by typing @ in the input field or clicking the bot icon.';

  @override
  String get onboardingStep3 => 'The sidebar shows you links and sources related to the currently selected news item. This helps you stay organized. Click the icon in the news item or header to display it.';

  @override
  String get onboardingStep4 => 'If you click on the icon, you\'ll add a bookmark to your chat, which you can rename by clicking on the three dots in the left sidebar.';

  @override
  String get onboardingShow => 'Show onboarding';

  @override
  String get onboardingShowSubtitle => 'Show the onboarding tutorial again';

  @override
  String pinnedMessages(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pinned messages',
      one: 'one pinned message',
    );
    return '$_temp0';
  }

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get privacyPolicyContent => 'Refer to the privacy notice provided by the operator of this CHATU instance. Contact the operator if no notice is linked.';

  @override
  String get sendMessage => 'Send message';

  @override
  String get rename => 'Rename';

  @override
  String get settings => 'Settings';

  @override
  String get showTable => 'Show table';

  @override
  String get statistics => 'Statistics';

  @override
  String get system => 'System';

  @override
  String get table => 'Table';

  @override
  String get tableDetailView => 'Table detail view';

  @override
  String get tableDetailViewHint => 'Tab on the table to view full contents';

  @override
  String get tablePreview => 'Table preview';

  @override
  String get tableSidebarHint => 'View table in sidebar →';

  @override
  String get theme => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get typingIndicatorPhrases => 'Thinking|Searching for an answer|Analyzing your question|Generating a response|Almost there';

  @override
  String get weblink => 'Link';
}
