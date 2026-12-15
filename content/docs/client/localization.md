---
title: Localization
description: Describes the localization mechanism
tags:
  - Flutter
  - Client
  - Linux
  - Web
  - Localization
weight: 6
---
# Localization (Internationalization)

## Overview and Purpose

CHATU supports **German and English** to serve TU Berlin's bilingual student population. The localization system handles:

1. **UI translations** - All button labels, tooltips, messages
2. **Server synchronization** - Bot responses match the selected language
3. **Persistence** - Language preference saved across sessions

### Why This Matters for CHATU

- TU Berlin has ~35% international students
- Administrative content is legally required in German
- Bot's knowledge base is bilingual (Rasa NLU models for both languages)
- Language affects which server-side model processes user queries

### Architecture Decision

CHATU uses **Flutter's `intl` package with ARB files** rather than runtime JSON loading:

**Benefits**:
- Compile-time type safety (IDE catches missing translations)
- No runtime JSON parsing (instant access)
- IDE autocomplete for translation keys

**Trade-off**: Must rebuild app to update translations (acceptable for academic context where translations are stable)

## File Structure

```
lib/l10n/
├── app_de.arb                    # German translations (manual)
├── app_en.arb                    # English translations (manual)
├── app_localizations.dart        # Base class (generated)
├── app_localizations_de.dart     # German impl (generated)
└── app_localizations_en.dart     # English impl (generated)
```

**Generated files** are created automatically by `flutter gen-l10n` (or `flutter run`).

## ARB File Format

### Simple Strings

**English** (`app_en.arb`):
```json
{
  "accept": "Accept",
  "cancel": "Cancel",
  "delete": "Delete"
}
```

**German** (`app_de.arb`):
```json
{
  "accept": "Akzeptieren",
  "cancel": "Abbrechen",
  "delete": "Löschen"
}
```

### Plurals (ICU Message Format)

**English**:
```json
{
  "pinnedMessages": "{count, plural, =1{one pinned message} other{{count} pinned messages}}"
}
```

**German**:
```json
{
  "pinnedMessages": "{count, plural, =1{eine gemerkte Nachricht} other{{count} gemerkte Nachrichten}}"
}
```

**Syntax**: `{parameter, plural, =1{singular} other{plural}}`

### Multi-line Content (Privacy Policy, Imprint)

Uses `\n\n` for paragraph breaks and supports Markdown:

```json
{
  "privacyPolicyContent": "We are excited that you want to try CHATU...\n\nPlease do not give CHATU any personal data...\n\nIf you have questions, contact: [email@example.com](mailto:email@example.com)"
}
```

Rendered with `flutter_markdown` package for formatting.

## Usage in Code

### Basic Access

```dart
import 'package:chatu/l10n/app_localizations.dart';

// In any widget with BuildContext:
Text(AppLocalizations.of(context)!.accept)

// Store in variable for multiple uses:
final l10n = AppLocalizations.of(context)!;
Text(l10n.accept)
Text(l10n.cancel)
```

### With Parameters (Plurals)

```dart
final count = pinnedMessages.length;
Text(AppLocalizations.of(context)!.pinnedMessages(count))

// count = 0: "0 pinned messages"
// count = 1: "one pinned message"  
// count = 5: "5 pinned messages"
```

### Date Formatting (Locale-Aware)

```dart
import 'package:intl/intl.dart';

// From message_bubble.dart
final timeFormat = DateFormat.jm(Localizations.localeOf(context).languageCode);
final formattedTime = timeFormat.format(widget.message.timestamp);

// English: "3:45 PM"
// German: "15:45"
```

## Adding New Translations

**Step 1**: Edit both ARB files

`app_en.arb`:
```json
{
  "exportButton": "Export",
  "exportSuccess": "Export successful"
}
```

`app_de.arb`:
```json
{
  "exportButton": "Exportieren",
  "exportSuccess": "Export erfolgreich"
}
```

**Step 2**: Generate code
```bash
flutter gen-l10n
```
Or just run the app (auto-generates).

**Step 3**: Use in code
```dart
ElevatedButton(
  onPressed: _export,
  child: Text(AppLocalizations.of(context)!.exportButton),
)
```

## Configuration

**pubspec.yaml**:
```yaml
flutter:
  generate: true
```

**l10n.yaml** (optional, uses defaults if not present):
```yaml
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_localizations.dart
```

**main.dart**:
```dart
MaterialApp(
  localizationsDelegates: [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: [Locale('de'), Locale('en')],
  locale: _currentLocale == 'system' 
    ? ui.window.locale 
    : Locale(_currentLocale),
  // ...
)
```

## Language Switching

### User Selection

**UI Flow** (from `single_choice_language.dart`):

```dart
SegmentedButton<String>(
  segments: [
    ButtonSegment(value: 'system', label: Text(l10n.system)),
    ButtonSegment(value: 'de', label: Text(l10n.de)),
    ButtonSegment(value: 'en', label: Text(l10n.en)),
  ],
  selected: {selection},
  onSelectionChanged: (newSelection) {
    setState(() {
      selection = newSelection.first;
      widget.setLanguage(selection);  // Callback to MyApp
    });
  },
)
```

**State Management** (from `main.dart`):

```dart
void _setLanguage(String languageCode) {
  setState(() {
    _currentLocale = languageCode;  // Triggers MaterialApp rebuild
  });
  StorageService.saveLanguage(languageCode);  // Persist to SharedPreferences
}
```

When `_currentLocale` changes, the entire app rebuilds with new translations.

### Server Synchronization

**Critical**: The bot must respond in the user's language.

**API Call** (from `api_service.dart`):

```dart
Future<void> setLanguage(String isoCode, String senderId) async {
  String language = isoCode == 'de' ? 'deutsch' : 'english';
  
  await http.post(
    backendEndpoint(['conversations', senderId, 'tracker', 'events']),
    headers: {'Content-Type': 'application/json; charset=UTF-8'},
    body: jsonEncode({
      'event': 'slot',        // Rasa tracker event
      'name': 'language',     // Slot name
      'value': language       // 'deutsch' or 'english'
    }),
  );
}
```

**When Called**:
1. **New conversation**: Sets initial language based on UI locale
2. **User changes language**: Updates server immediately
3. **Bot triggers switch**: Auto-detects from bot response

### Auto-Detection from Bot Response

**Pattern** (from `api_service.dart`):

```dart
// After receiving bot message:
if (message.content.startsWith('Wir werden ab jetzt auf deutsch')) {
  setLanguage('de');
} else if (message.content.startsWith("We'll talk to you in english")) {
  setLanguage('en');
}
```

**How It Works**:
```
User sends message in German
    ↓
Server detects German language
    ↓
Server sends intro: "Wir werden ab jetzt auf deutsch..."
    ↓
Client detects this string
    ↓
Calls setLanguage('de')
    ↓
UI switches to German + saves preference
```

**Note**: These trigger strings are **hardcoded**. If the server changes the exact wording, detection breaks.

## Common Issues

### Missing Translation Key

**Error**: `The getter 'myNewKey' isn't defined for the class 'AppLocalizations'`

**Cause**: Key exists in one ARB file but not the other.

**Fix**:
```bash
# Check both files have the key
grep "myNewKey" lib/l10n/*.arb

# Add to missing file
# Run flutter gen-l10n
```

### Text Overflow (German Longer)

**Problem**: German text is often 20-30% longer than English.

**Example**:
- English: "Settings" (8 chars)
- German: "Einstellungen" (13 chars)

**Solutions**:

```dart
// Fixed width
SizedBox(width: 100, child: Text(l10n.settings))

// Flexible with overflow handling
Flexible(
  child: Text(l10n.settings, overflow: TextOverflow.ellipsis),
)
```

### Language Not Syncing with Server

**Symptom**: UI in German, bot responds in English.

**Debug**:
```dart
// In api_service.dart
print('Setting language: $isoCode for sender: $senderId');
print('Response status: ${response.statusCode}');
```

**Common Causes**:
- Network error (check CORS configuration)
- Wrong conversation ID (stale reference after delete)
- Server not accepting tracker events

## Best Practices

### 1. Keep ARB Files in Sync

Every key in `app_en.arb` must also be in `app_de.arb` (and vice versa).

**Quick Check**:
```bash
# Count keys in each file (should be equal)
grep -c '":' lib/l10n/app_en.arb
grep -c '":' lib/l10n/app_de.arb
```

### 2. Use Descriptive Key Names

**Good** (used in CHATU):
```json
{
  "messageInteractionCopyTooltip": "Copy message",
  "messageInteractionCopySnackbar": "Message copied to clipboard."
}
```

**Bad**:
```json
{
  "tooltip1": "Copy message",
  "msg1": "Message copied to clipboard."
}
```

Grouped by feature (`messageInteraction...`) makes related strings easy to find.

### 3. Test Both Languages

**Checklist for new translations**:
- [ ] Key in both ARB files
- [ ] `flutter gen-l10n` runs without errors
- [ ] English UI shows English text
- [ ] German UI shows German text  
- [ ] Text doesn't overflow in either language
- [ ] Plurals work (test count=0, count=1, count=2)

### 4. Don't Commit Generated Files

`.gitignore`:
```
lib/l10n/app_localizations*.dart
```

**Why**: Generated files differ slightly between developers/environments. Let each developer generate their own.

## Summary

### Localization Flow

```
Edit ARB files (app_en.arb, app_de.arb)
    ↓
Run flutter gen-l10n (or flutter run)
    ↓
Import AppLocalizations in widget
    ↓
Access via AppLocalizations.of(context)!.keyName
    ↓
User changes language in settings
    ↓
UI rebuilds with new locale
    ↓
Server language slot updated
    ↓
Bot responds in matching language
```

### Key Files

- **Source**: `lib/l10n/app_*.arb` (edit these)
- **Generated**: `lib/l10n/app_localizations*.dart` (don't edit)
- **Config**: `pubspec.yaml` (`generate: true`)
- **UI**: `lib/screens/single_choice_language.dart`
- **Server Sync**: `lib/services/api_service.dart` (`setLanguage()`)
