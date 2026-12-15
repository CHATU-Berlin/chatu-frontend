import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en')
  ];

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @bookmarkedMessages.
  ///
  /// In en, this message translates to:
  /// **'Saved messages'**
  String get bookmarkedMessages;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @confirmDeletion.
  ///
  /// In en, this message translates to:
  /// **'Confirm Deletion'**
  String get confirmDeletion;

  /// No description provided for @confirmDeletionContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all data? This cannot be undone.'**
  String get confirmDeletionContent;

  /// No description provided for @de.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get de;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteEverything.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteEverything;

  /// No description provided for @deleteEverythingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data including conversations'**
  String get deleteEverythingSubtitle;

  /// No description provided for @en.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get en;

  /// No description provided for @exportConversations.
  ///
  /// In en, this message translates to:
  /// **'Export conversations'**
  String get exportConversations;

  /// No description provided for @exportConversationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download all messages as a JSON file'**
  String get exportConversationsSubtitle;

  /// No description provided for @exportConversationsSuccess.
  ///
  /// In en, this message translates to:
  /// **'Exported conversations successfully'**
  String get exportConversationsSuccess;

  /// No description provided for @imprint.
  ///
  /// In en, this message translates to:
  /// **'Imprint'**
  String get imprint;

  /// No description provided for @imprintContent.
  ///
  /// In en, this message translates to:
  /// **'Contact the organisation hosting this CHATU instance for its operator details.'**
  String get imprintContent;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @mentionBotTooltip.
  ///
  /// In en, this message translates to:
  /// **'Mention bot'**
  String get mentionBotTooltip;

  /// No description provided for @messageInteractionCopySnackbar.
  ///
  /// In en, this message translates to:
  /// **'Message copied to clipboard.'**
  String get messageInteractionCopySnackbar;

  /// No description provided for @messageInteractionCopyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy message'**
  String get messageInteractionCopyTooltip;

  /// No description provided for @messageInteractionDownvoteSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Message downvoted. Thank you for your feedback!'**
  String get messageInteractionDownvoteSnackbar;

  /// No description provided for @messageInteractionDownvoteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Downvote message'**
  String get messageInteractionDownvoteTooltip;

  /// No description provided for @messageInteractionPinSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Message bookmarked!'**
  String get messageInteractionPinSnackbar;

  /// No description provided for @messageInteractionPinTooltip.
  ///
  /// In en, this message translates to:
  /// **'Bookmark message'**
  String get messageInteractionPinTooltip;

  /// No description provided for @messageInteractionUnpinSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Message removed from bookmarks!'**
  String get messageInteractionUnpinSnackbar;

  /// No description provided for @messageInteractionUnpinTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unbookmark message'**
  String get messageInteractionUnpinTooltip;

  /// No description provided for @messageInteractionUpvoteSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Message upvoted. Thank you for your feedback!'**
  String get messageInteractionUpvoteSnackbar;

  /// No description provided for @messageInteractionUpvoteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Upvote message'**
  String get messageInteractionUpvoteTooltip;

  /// No description provided for @messageInteractionSelectForSidebarTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show details in sidebar'**
  String get messageInteractionSelectForSidebarTooltip;

  /// No description provided for @sidebarPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select a message to show its details'**
  String get sidebarPlaceholder;

  /// No description provided for @messageToChatu.
  ///
  /// In en, this message translates to:
  /// **'Message to CHATU'**
  String get messageToChatu;

  /// No description provided for @newConversation.
  ///
  /// In en, this message translates to:
  /// **'New Conversation'**
  String get newConversation;

  /// No description provided for @newName.
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get newName;

  /// No description provided for @onboardingDone.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get onboardingDone;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingStep1.
  ///
  /// In en, this message translates to:
  /// **'Welcome to CHATU! I will show you the most important information. Don\'t worry, you don\'t have to remember everything, you can restart me at any time in the settings!'**
  String get onboardingStep1;

  /// No description provided for @onboardingStep1Mobile.
  ///
  /// In en, this message translates to:
  /// **'Welcome to CHATU! I will show you the most important information. Don\'t worry, you don\'t have to remember everything. You can find the settings and restart this guide via the ☰ menu.'**
  String get onboardingStep1Mobile;

  /// No description provided for @onboardingStep2.
  ///
  /// In en, this message translates to:
  /// **'You can address different bots by typing @ in the input field or clicking the bot icon.'**
  String get onboardingStep2;

  /// No description provided for @onboardingStep3.
  ///
  /// In en, this message translates to:
  /// **'The sidebar shows you links and sources related to the currently selected news item. This helps you stay organized. Click the icon in the news item or header to display it.'**
  String get onboardingStep3;

  /// No description provided for @onboardingStep4.
  ///
  /// In en, this message translates to:
  /// **'If you click on the icon, you\'ll add a bookmark to your chat, which you can rename by clicking on the three dots in the left sidebar.'**
  String get onboardingStep4;

  /// No description provided for @onboardingShow.
  ///
  /// In en, this message translates to:
  /// **'Show onboarding'**
  String get onboardingShow;

  /// No description provided for @onboardingShowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show the onboarding tutorial again'**
  String get onboardingShowSubtitle;

  /// No description provided for @pinnedMessages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{one pinned message} other{{count} pinned messages}}'**
  String pinnedMessages(num count);

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyContent.
  ///
  /// In en, this message translates to:
  /// **'Refer to the privacy notice provided by the operator of this CHATU instance. Contact the operator if no notice is linked.'**
  String get privacyPolicyContent;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get sendMessage;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @showTable.
  ///
  /// In en, this message translates to:
  /// **'Show table'**
  String get showTable;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @table.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get table;

  /// No description provided for @tableDetailView.
  ///
  /// In en, this message translates to:
  /// **'Table detail view'**
  String get tableDetailView;

  /// No description provided for @tableDetailViewHint.
  ///
  /// In en, this message translates to:
  /// **'Tab on the table to view full contents'**
  String get tableDetailViewHint;

  /// No description provided for @tablePreview.
  ///
  /// In en, this message translates to:
  /// **'Table preview'**
  String get tablePreview;

  /// No description provided for @tableSidebarHint.
  ///
  /// In en, this message translates to:
  /// **'View table in sidebar →'**
  String get tableSidebarHint;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @typingIndicatorPhrases.
  ///
  /// In en, this message translates to:
  /// **'Thinking|Searching for an answer|Analyzing your question|Generating a response|Almost there'**
  String get typingIndicatorPhrases;

  /// No description provided for @weblink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get weblink;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de': return AppLocalizationsDe();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
