// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get accept => 'Akzeptieren';

  @override
  String get bookmarkedMessages => 'Gemerkte Nachrichten';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get close => 'Schließen';

  @override
  String get confirmDeletion => 'Löschungsbestätigung';

  @override
  String get confirmDeletionContent => 'Sind Sie sicher, dass Sie alle Daten löschen möchten? Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get de => 'Deutsch';

  @override
  String get delete => 'Löschen';

  @override
  String get deleteEverything => 'Alles löschen';

  @override
  String get deleteEverythingSubtitle => 'Alle Daten inklusive Unterhaltungen löschen';

  @override
  String get en => 'English';

  @override
  String get exportConversations => 'Unterhaltungen exportieren';

  @override
  String get exportConversationsSubtitle => 'Alle Nachrichten als JSON-Datei herunterladen';

  @override
  String get exportConversationsSuccess => 'Unterhaltungen erfolgreich exportiert';

  @override
  String get imprint => 'Impressum';

  @override
  String get imprintContent => 'Wende dich für Angaben zum Betreiber an die Stelle, die diese CHATU-Instanz bereitstellt.';

  @override
  String get language => 'Sprache';

  @override
  String get mentionBotTooltip => 'Bot ansprechen';

  @override
  String get messageInteractionCopySnackbar => 'Nachricht in Zwischenablage kopiert.';

  @override
  String get messageInteractionCopyTooltip => 'Nachricht kopieren';

  @override
  String get messageInteractionDownvoteSnackbar => 'Nachricht als nicht hilfreich bewertet. Danke für dein Feedback!';

  @override
  String get messageInteractionDownvoteTooltip => 'Nicht hilfreich';

  @override
  String get messageInteractionPinSnackbar => 'Nachricht zur Liste gemerkter Nachrichten hinzugefügt!';

  @override
  String get messageInteractionPinTooltip => 'Nachricht merken';

  @override
  String get messageInteractionUnpinSnackbar => 'Nachricht von der Liste gemerkter Nachrichten entfernt!';

  @override
  String get messageInteractionUnpinTooltip => 'Nachricht nicht mehr merken';

  @override
  String get messageInteractionUpvoteSnackbar => 'Nachricht als hilfreich bewertet. Danke für dein Feedback!';

  @override
  String get messageInteractionUpvoteTooltip => 'Hilfreich';

  @override
  String get messageInteractionSelectForSidebarTooltip => 'Details in Sidebar anzeigen';

  @override
  String get sidebarPlaceholder => 'Wähle eine Nachricht aus um ihre Details anzuzeigen';

  @override
  String get messageToChatu => 'Nachricht an CHATU';

  @override
  String get newConversation => 'Neue Unterhaltung';

  @override
  String get newName => 'Neuer Name';

  @override
  String get onboardingDone => 'Los geht\'s';

  @override
  String get onboardingNext => 'Nächste';

  @override
  String get onboardingSkip => 'Überspringen';

  @override
  String get onboardingStep1 => 'Willkommen bei CHATU! Ich zeige dir die wichtigsten Informationen. Keine Sorge, du musst nicht alles wissen, du kannst mich jederzeit in den Einstellungen neu starten!';

  @override
  String get onboardingStep1Mobile => 'Willkommen bei CHATU! Ich zeige dir die wichtigsten Informationen. Keine Sorge, du musst nicht alles wissen. Du findest die Einstellungen und kannst diese Anleitung über das ☰ Menü neu starten.';

  @override
  String get onboardingStep2 => 'Du kannst verschiedene Bots ansprechen, indem du @ in das Eingabefeld tippst oder auf das Bot Symbol klickst.';

  @override
  String get onboardingStep3 => 'Die Seitenleiste zeigt dir die Links und Quellen zur aktuell ausgewählten Nachricht. So behältst du den Überblick. Klicke auf das Symbol in der Nachricht oder Kopfzeile, um sie einzublenden.';

  @override
  String get onboardingStep4 => 'Wenn du auf das Symbol klickst, merkst du dir eine Nachricht für deinen Chat. Die so markierten Nachrichten erscheinen in der linken Seitenleiste, wo du sie auch umbenennen kannst.';

  @override
  String get onboardingShow => 'Onboarding anzeigen';

  @override
  String get onboardingShowSubtitle => 'Zeige das Onboarding-Tutorial erneut';

  @override
  String pinnedMessages(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gemerkte Nachrichten',
      one: 'eine gemerkte Nachricht',
    );
    return '$_temp0';
  }

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get privacyPolicyContent => 'Für die Verarbeitung von Daten gilt die Datenschutzerklärung des Betreibers dieser CHATU-Instanz. Bitte frage beim Betreiber nach, wenn kein Hinweis verlinkt ist.';

  @override
  String get sendMessage => 'Nachricht senden';

  @override
  String get rename => 'Umbenennen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get showTable => 'Tabelle anzeigen';

  @override
  String get statistics => 'Statistiken';

  @override
  String get system => 'System';

  @override
  String get table => 'Tabelle';

  @override
  String get tableDetailView => 'Tabellendetailansicht';

  @override
  String get tableDetailViewHint => 'Auf die Tabelle tippen um vollständigen Inhalt anzuzeigen';

  @override
  String get tablePreview => 'Tabellenvorschau';

  @override
  String get tableSidebarHint => 'Tabelle in Sidebar anzeigen →';

  @override
  String get theme => 'Thema';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeLight => 'Hell';

  @override
  String get typingIndicatorPhrases => 'Denke nach|Suche eine Antwort|Analysiere deine Frage|Erstelle eine Antwort|Fast fertig';

  @override
  String get weblink => 'Link';
}
