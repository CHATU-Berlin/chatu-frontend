---
title: Project Structure
description: Describes the project structure
tags:
  - Flutter
  - Client
  - Linux
  - Web
  - Project Structure
weight: 1
---
# Project Structure and Navigation

## Overview and Purpose

The CHATU Flutter application follows a **feature-based organization** with clear separation of concerns. Understanding the project structure helps developers:

1. **Quickly locate code** - Find the right file for bug fixes or features
2. **Understand dependencies** - See how components relate to each other
3. **Maintain consistency** - Add new features following established patterns
4. **Avoid circular dependencies** - Respect the architectural layers

### Design Philosophy

The structure reflects **layered architecture**:

```
Presentation Layer (screens/, widgets/)
    ↓ uses
Business Logic Layer (services/)
    ↓ uses
Data Layer (models/)
```

Each layer depends only on layers below it, never above.

## Root Directory Structure

```
chatu/
├── lib/                    # All Dart source code
├── assets/                 # Images, fonts, static files
├── web/                    # Web-specific files (index.html, manifest.json)
├── test/                   # Unit and widget tests
├── pubspec.yaml            # Dependencies and app configuration
├── l10n.yaml               # Localization configuration
└── analysis_options.yaml  # Linter rules
```

### Key Configuration Files

**pubspec.yaml**:
- Dependencies (`flutter`, `hive`, `http`, etc.)
- Assets (`assets/logo.png`, `assets/favicon.png`)
- Flutter configuration (`generate: true` for l10n)

**l10n.yaml**:
- ARB file location (`lib/l10n`)
- Template file (`app_en.arb`)
- Output class name (`app_localizations.dart`)

**analysis_options.yaml**:
- Linter rules (enforces code style)
- Warnings and errors configuration

## lib/ Directory Structure

```
lib/
├── main.dart                   # App entry point
├── colors.dart                 # Color scheme constants
├── l10n/                       # Localization (translations)
│   ├── app_en.arb
│   ├── app_de.arb
│   └── app_localizations*.dart (generated)
├── models/                     # Data models
│   ├── conversation.dart
│   ├── message.dart
│   ├── button.dart
│   └── sidebar_card.dart
├── screens/                    # Full-page screens
│   ├── home_page.dart
│   ├── settings_modal.dart
│   ├── imprint_modal.dart
│   ├── privacy_modal.dart
│   ├── single_choice_language.dart
│   └── single_choice_theme.dart
├── widgets/                    # Reusable UI components
│   ├── navbar.dart
│   ├── chat.dart
│   ├── sidebar.dart
│   ├── message_bubble.dart
│   ├── button_response_widget.dart
│   ├── icon_button_dropdown_chips.dart
│   ├── menu_item.dart
│   ├── table_preview.dart
│   ├── table_modal.dart
│   ├── typing_indicator.dart
│   └── weblink_preview.dart
├── services/                   # Business logic and data access
│   ├── api_service.dart
│   ├── storage_service.dart
│   ├── conversation_repository.dart
│   ├── conversation_repository_native.dart
│   └── conversation_repository_web.dart
└── utils/                      # Helper functions
    └── text_sanitizer.dart
```

## Directory Purposes

### models/

**Purpose**: Data classes that represent the app's core entities.

**Files**:
- `conversation.dart` - Chat session with messages
- `message.dart` - Individual chat message with parsing logic
- `button.dart` - Quick-reply button from bot
- `sidebar_card.dart` - Supplementary info card

**Characteristics**:
- Extend `HiveObject` for persistence
- Include `toJson()`/`fromJson()` methods
- Contain business logic related to the model (e.g., `message.dart` has table parsing)
- Have `*.g.dart` generated files for Hive serialization

**When to add a file here**: Creating a new persistent data structure.

### screens/

**Purpose**: Top-level pages and modal dialogs.

**Files**:
- `home_page.dart` - Main app screen (3-column layout)
- `settings_modal.dart` - Settings dialog
- `privacy_modal.dart` - Privacy policy (first-run)
- `imprint_modal.dart` - Legal imprint
- `single_choice_*.dart` - Settings option selectors

**Characteristics**:
- Usually `StatefulWidget` (manage their own state or lift from parent)
- Contain layout scaffolding (AppBar, Drawer, body structure)
- Orchestrate multiple widgets
- Handle navigation between screens

**When to add a file here**: Creating a new full-screen view or modal dialog.

### widgets/

**Purpose**: Reusable UI components used within screens.

**Organization**:

**Main Layout Components**:
- `navbar.dart` - Left sidebar (conversations list)
- `chat.dart` - Center area (message list + input)
- `sidebar.dart` - Right sidebar (message details)

**Message Display**:
- `message_bubble.dart` - Individual message container
- `button_response_widget.dart` - Bot quick-reply buttons
- `typing_indicator.dart` - Animated "bot is typing" indicator

**Special Content Types**:
- `table_preview.dart` - Truncated table preview
- `table_modal.dart` - Full-screen table view
- `weblink_preview.dart` - Rich link preview with metadata

**Helper Components**:
- `icon_button_dropdown_chips.dart` - Bot mention selector
- `menu_item.dart` - Data class for menu items

**Characteristics**:
- Usually `StatelessWidget` (receive data via props)
- Focused on single responsibility
- Reusable across different screens
- No direct state management (callbacks to parent)

**When to add a file here**: Creating a new reusable component or extracting complex UI from a screen.

### services/

**Purpose**: Business logic, API calls, and data persistence.

**Files**:

**API Communication**:
- `api_service.dart` - HTTP calls to CHATU server
  - `sendMessage()` - POST message to bot
  - `setLanguage()` - Update language preference
  - `sendFeedback()` - Send upvote/downvote

**Data Persistence**:
- `storage_service.dart` - SharedPreferences wrapper
  - Theme, language, privacy acceptance
  - Sidebar width
  - All `static` methods for easy access
  
- `conversation_repository.dart` - Hive database access
  - CRUD operations for conversations
  - Export to JSON
  
- `conversation_repository_native.dart` - Stub for mobile
- `conversation_repository_web.dart` - Web-specific file download

**Characteristics**:
- Pure Dart (no UI dependencies except for conditionals)
- Often `static` methods (singleton pattern)
- Return `Future<T>` for async operations
- Throw exceptions on errors (caught by UI layer)

**When to add a file here**: 
- New API endpoint integration
- New data storage mechanism
- Complex business logic that shouldn't live in widgets

### utils/

**Purpose**: Pure utility functions with no dependencies.

**Files**:
- `text_sanitizer.dart` - HTML to Markdown conversion

**Characteristics**:
- Static methods only
- No state, no side effects
- Easy to unit test
- No Flutter dependencies (could be used in Dart CLI app)

**When to add a file here**: Pure helper functions used across multiple features.

### l10n/

**Purpose**: Internationalization strings and generated localization code.

**Files** (see [Localization Documentation](localization.md) for details):
- `app_en.arb` - English translations (manual)
- `app_de.arb` - German translations (manual)
- `app_localizations*.dart` - Generated classes (don't edit)

## File Naming Conventions

### Pattern: `feature_description.dart`

**Examples**:
- `message_bubble.dart` - Message display bubble
- `conversation_repository.dart` - Conversation data access
- `single_choice_language.dart` - Language selector widget
- `icon_button_dropdown_chips.dart` - Bot mention dropdown

### Suffixes

| Suffix | Meaning | Example |
|--------|---------|---------|
| `_modal` | Full-screen dialog | `settings_modal.dart` |
| `_widget` | Reusable component | `button_response_widget.dart` |
| `_service` | Business logic | `api_service.dart`, `storage_service.dart` |
| `_repository` | Data access layer | `conversation_repository.dart` |
| `_preview` | Abbreviated view | `table_preview.dart`, `weblink_preview.dart` |
| `.g.dart` | Generated code | `conversation.g.dart`, `message.g.dart` |

### Special Cases

**Platform-specific files**:
- `conversation_repository_web.dart` - Web implementation
- `conversation_repository_native.dart` - Mobile/desktop implementation

**Page-level files**:
- `home_page.dart` - Main screen (not a modal)
- `main.dart` - App entry point

## Common Navigation Tasks

### "Where do I find...?"

**...the main app layout?**
→ `lib/screens/home_page.dart`

**...the message list rendering?**
→ `lib/widgets/chat.dart` (list builder)
→ `lib/widgets/message_bubble.dart` (individual message)

**...how messages are parsed from the server?**
→ `lib/models/message.dart` (`Message.fromJson()`)

**...the API call to send a message?**
→ `lib/services/api_service.dart` (`sendMessage()`)

**...where conversations are stored?**
→ `lib/services/conversation_repository.dart`
→ Browser IndexedDB (via Hive)

**...the color scheme?**
→ `lib/colors.dart`

**...translation strings?**
→ `lib/l10n/app_en.arb` (English)
→ `lib/l10n/app_de.arb` (German)

**...the settings dialog?**
→ `lib/screens/settings_modal.dart`

**...the table rendering logic?**
→ `lib/models/message.dart` (`convertTable()`)
→ `lib/widgets/table_preview.dart` (truncated view)
→ `lib/widgets/table_modal.dart` (full view)

**...the sidebar content?**
→ `lib/widgets/sidebar.dart`

**...the typing indicator animation?**
→ `lib/widgets/typing_indicator.dart`

**...SharedPreferences usage?**
→ `lib/services/storage_service.dart`

**...the app entry point?**
→ `lib/main.dart`

## Dependency Flow

### Top-Down (most dependent to least dependent)

```
main.dart
    ↓
screens/ (home_page.dart, settings_modal.dart, etc.)
    ↓
widgets/ (navbar.dart, chat.dart, sidebar.dart, message_bubble.dart, etc.)
    ↓
services/ (api_service.dart, conversation_repository.dart, storage_service.dart)
    ↓
models/ (conversation.dart, message.dart, button.dart, sidebar_card.dart)
    ↓
utils/ (text_sanitizer.dart)
```

### Import Rules

**Allowed**:
```dart
// Screens can import widgets
import 'package:chatu/widgets/chat.dart';

// Widgets can import services
import 'package:chatu/services/api_service.dart';

// Services can import models
import 'package:chatu/models/message.dart';

// Models can import utils
import 'package:chatu/utils/text_sanitizer.dart';
```

**Not allowed**:
```dart
// Models should NOT import services
import 'package:chatu/services/api_service.dart';

// Services should NOT import widgets
import 'package:chatu/widgets/chat.dart';
```

**Exception**: `models/message.dart` includes parsing logic (borderline service logic), but kept in model for cohesion.

## Generated Files

### Do Not Edit Manually

**Hive Type Adapters**:
- `lib/models/conversation.g.dart`
- `lib/models/message.g.dart`
- `lib/models/sidebar_card.g.dart`

**Localization**:
- `lib/l10n/app_localizations.dart`
- `lib/l10n/app_localizations_de.dart`
- `lib/l10n/app_localizations_en.dart`

### How to Regenerate

**Hive adapters** (after modifying `@HiveField` in models):
```bash
flutter pub run build_runner build
```

**Localizations** (after editing ARB files):
```bash
flutter gen-l10n
```
Or just `flutter run` (auto-generates).

## Adding New Features

### Example: Add a "Search Messages" Feature

**Step 1: Determine scope**
- Need UI widget? → `widgets/message_search.dart`
- Need search logic? → Add method to `services/conversation_repository.dart`
- Need search results model? → Probably reuse existing `Message` model

**Step 2: Create files**

```dart
// lib/services/conversation_repository.dart
Future<List<Message>> searchMessages(String query) async {
  final allConversations = getAllConversations();
  final allMessages = allConversations
      .expand((conv) => conv.messages)
      .where((msg) => msg.content.toLowerCase().contains(query.toLowerCase()))
      .toList();
  return allMessages;
}
```

```dart
// lib/widgets/message_search.dart
class MessageSearch extends StatefulWidget {
  final Function(Message) onMessageSelected;
  
  @override
  Widget build(BuildContext context) {
    // Search input + results list
  }
}
```

**Step 3: Integrate into UI**

```dart
// lib/widgets/navbar.dart (or wherever appropriate)
IconButton(
  icon: Icon(Icons.search),
  onPressed: () {
    showDialog(
      context: context,
      builder: (context) => MessageSearch(
        onMessageSelected: (message) {
          // Jump to message
        },
      ),
    );
  },
)
```

**Step 4: Add translations**

```json
// lib/l10n/app_en.arb
{
  "searchMessages": "Search messages",
  "searchPlaceholder": "Type to search..."
}
```

**Step 5: Test**
- Create widget test for `MessageSearch`
- Test search logic in `conversation_repository.dart`

## Testing Structure

```
test/
├── models/
│   ├── message_test.dart           # Test message parsing
│   └── conversation_test.dart      # Test conversation CRUD
├── services/
│   ├── storage_service_test.dart   # Test SharedPreferences wrapper
│   └── text_sanitizer_test.dart    # Test HTML→Markdown
└── widgets/
    ├── message_bubble_test.dart    # Widget rendering tests
    └── chat_test.dart              # Widget interaction tests
```

**Pattern**: Mirror `lib/` structure in `test/` directory.

## Assets Organization

```
assets/
├── logo.png          # CHATU branding (navbar header)
└── favicon.png       # Browser tab icon
```

**Referenced in pubspec.yaml**:
```yaml
flutter:
  assets:
    - assets/logo.png
    - assets/favicon.png
```

**Usage**:
```dart
Image.asset('assets/logo.png', width: 180, height: 180)
```

## Web-Specific Files

```
web/
├── index.html              # HTML shell
├── manifest.json           # PWA metadata
├── favicon.png             # Browser icon
└── icons/                  # PWA icons (various sizes)
    ├── Icon-192.png
    └── Icon-512.png
```

**Note**: `web/` directory only matters for web builds. Mobile builds ignore these files.

## Quick Reference: Common Modifications

| Task | Files to Edit |
|------|---------------|
| Add new translation | `lib/l10n/app_en.arb`, `lib/l10n/app_de.arb` → run `flutter gen-l10n` |
| Change color scheme | `lib/colors.dart` |
| Add new message type | `lib/models/message.dart` (detection + parsing), `lib/widgets/message_bubble.dart` (rendering) |
| Add API endpoint | `lib/services/api_service.dart` |
| Add persistent setting | `lib/services/storage_service.dart` (add key + methods) |
| Modify conversation list | `lib/widgets/navbar.dart` |
| Change message display | `lib/widgets/message_bubble.dart` |
| Add Hive field | Model file → add `@HiveField(N)` → run `flutter pub run build_runner build` |

## File Size Guidelines

**Current Stats** (approximate):

| File | Lines | Purpose |
|------|-------|---------|
| `home_page.dart` | ~450 | Main layout + state orchestration |
| `message.dart` | ~350 | Message model + parsing logic |
| `chat.dart` | ~250 | Chat UI + input handling |
| `navbar.dart` | ~300 | Conversation list + navigation |
| `message_bubble.dart` | ~300 | Message display + interactions |
| `sidebar.dart` | ~200 | Sidebar rendering |

**When to split a file**:
- Exceeds ~400 lines
- Contains multiple unrelated responsibilities
- Hard to navigate/understand

**Example**: If `message_bubble.dart` grows to 500+ lines, consider extracting:
- `message_actions.dart` - Action button row
- `message_content.dart` - Content rendering by type

## Summary

### Key Principles

1. **Feature-based organization** - Related files grouped together
2. **Layered architecture** - Presentation → Services → Models
3. **Clear naming** - File name describes purpose
4. **Separation of concerns** - Each file has one primary responsibility
5. **Platform abstraction** - Conditional imports for web vs. native

### Navigation Strategy

**By functionality**:
- UI component → `widgets/`
- Full screen → `screens/`
- Data structure → `models/`
- API/storage → `services/`
- Pure logic → `utils/`

**By feature**:
- Messages → `message.dart`, `message_bubble.dart`, `message.g.dart`
- Conversations → `conversation.dart`, `conversation_repository.dart`, `conversation.g.dart`
- Localization → `l10n/` directory
- Settings → `settings_modal.dart`, `storage_service.dart`

### When Adding New Code

1. **Identify layer** - Is this UI, business logic, or data?
2. **Check existing files** - Can I add to an existing file?
3. **Follow conventions** - Use same patterns as similar features
4. **Update tests** - Mirror structure in `test/` directory
5. **Add translations** - Update ARB files if user-facing text
