---
title: Local Storage
description: Describes the local storage functionality
tags:
  - Flutter
  - Client
  - Linux
  - Web
  - Local Storage
weight: 2
---
# Local Storage in the Browser

## Overview and Purpose

The CHATU application implements a **client-side storage strategy** for persisting user preferences and conversation data entirely within the browser. This architectural decision means:

- **No server-side user accounts**: All data remains on the user's device
- **Privacy-first approach**: User conversations and settings never leave the local browser
- **Offline-capable preferences**: Theme, language, and UI settings persist across sessions
- **Session continuity**: Users can close and reopen the app without losing conversation history

### Why This Matters

This storage approach has several important consequences:

1. **Data Isolation**: Each browser/device maintains its own independent data. Users cannot access their conversations from different devices.
2. **Privacy Compliance**: Since conversation data is stored locally, it aligns with the privacy policy that explicitly states "settings are stored in the browser's local storage" and "data is not transmitted to servers."
3. **Browser Dependency**: Data can be lost if users clear browser storage or switch browsers. There's no cloud backup.
4. **Storage Limits**: Browser storage has size limitations (typically 5-10MB for localStorage, larger for IndexedDB/Hive).

## Dual Storage Architecture

The app uses two complementary storage technologies, each suited to different data types:

### SharedPreferences (localStorage)
**Best for**: Simple key-value pairs, user preferences
- Stores primitive types (String, bool, int, double)
- Fast synchronous access
- Limited to ~5MB storage quota
- Persists until explicitly cleared or browser storage is wiped

### Hive (IndexedDB)
**Best for**: Complex structured data, large datasets
- Stores custom Dart objects with type safety
- Efficient binary serialization
- Larger storage capacity (~50MB+ depending on browser)
- Requires code generation for TypeAdapters

## Currently Stored Data

### SharedPreferences Keys
```dart
// Theme setting (system/light/dark)
static const String themeKey = "theme";

// Language preference (system/de/en)
static const String languageKey = "languageCode";

// Privacy modal acceptance status (bool)
static const String privacyModalKey = "hasSeenPrivacyModal";

// Sidebar width in pixels (double, default: 300px)
static const String sidebarWidthKey = "sidebarWidth";
```

### Hive Data Models
- **Conversations** (`typeId: 2`): Chat sessions with metadata (timestamp, name, ID)
- **Messages** (`typeId: 1`): Individual chat messages with content, owner, ratings, pins
- **SidebarCards** (`typeId: 3`): Structured sidebar content with images, URLs, tables

## Adding New Data to SharedPreferences

**Step 1**: Define a key constant in `lib/services/storage_service.dart`
```dart
static const String myNewKey = "my_data";
```

**Step 2**: Add a save method
```dart
static Future<void> saveMyData(String value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(myNewKey, value);
}
```

**Step 3**: Add a load method with default value
```dart
static Future<String> loadMyData() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(myNewKey) ?? "default_value";
}
```

**Step 4** (optional): Add to `resetAllSettings()` if it should be cleared on data deletion
```dart
static Future<void> resetAllSettings() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear(); // Already clears all keys
}
```

## Working with Hive for Complex Data

**Central Management**: `lib/services/conversation_repository.dart`

### When to Use Hive Instead of SharedPreferences
- Storing lists or collections of objects
- Data models with nested structures
- Need for efficient querying or filtering
- Data that benefits from type safety and serialization

### Important Notes About Hive
1. **Code Generation Required**: After modifying Hive models (`@HiveType`, `@HiveField`), regenerate adapters:
   ```bash
   flutter pub run build_runner build
   ```

2. **Type Registration**: All Hive types must be registered in `main.dart` before use:
   ```dart
   Hive.registerAdapter(MessageAdapter());
   Hive.registerAdapter(ConversationAdapter());
   Hive.registerAdapter(SidebarCardAdapter());
   ```

3. **Box Management**: Boxes must be opened before accessing data:
   ```dart
   final box = await Hive.openBox<Conversation>('conversationsBox');
   ```

## Best Practices

### Data Validation
Always provide default values when loading data, as storage may be empty or corrupted:
```dart
return prefs.getString(key) ?? "safe_default";
```

### Privacy Considerations
- Never store sensitive data (passwords, API keys, personal identifiable information)
- Current implementation correctly stores only UI preferences and anonymized conversation data
- The `privacyModalKey` ensures users explicitly consent before data is stored

### Storage Cleanup
The app provides a "Delete Everything" function that:
1. Clears all SharedPreferences data
2. Removes all Hive conversations
3. Resets the app to initial state

This is accessible through Settings → Delete Everything.

### Performance Tips
- SharedPreferences reads are fast; use them for frequently accessed settings
- Hive boxes should be opened once and reused, not opened/closed repeatedly
- Avoid storing large binary blobs in localStorage; use Hive for those

## Browser Compatibility

- **Desktop**: Chrome, Firefox, Safari, Edge (all modern versions)
- **Mobile Web**: iOS Safari, Chrome Mobile, Firefox Mobile
- **Storage Persistence**: Most browsers support persistent storage by default, but users can clear it manually
- **Incognito/Private Mode**: Data is cleared when the session ends

## Troubleshooting

**Data not persisting?**
- Check browser settings allow localStorage/IndexedDB
- Verify the app isn't running in incognito mode
- Ensure no browser extensions are blocking storage

**"Failed to open box" error?**
- Clear browser cache and reload
- Check browser console for IndexedDB quota errors
- Verify Hive adapters are properly registered
