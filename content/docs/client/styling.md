---
title: Markdown Styling in CHATU
description: Describes the markdown styling workflow
tags:
  - Flutter
  - Client
  - Linux
  - Web
  - Markdown Styling
weight: 7
---
# Markdown Styling in CHATU

## Overview

CHATU uses `flutter_markdown` to render formatted text throughout the application. This document explains how to centralize and customize markdown styling to maintain consistent visual appearance across all markdown-rendered content.

## Current Implementation

Currently, markdown styling is defined inline at each usage point. For example, in `message_bubble.dart`:

```dart
MarkdownBody(
  data: TextSanitizer.ensureMarkdown(widget.message.content),
  selectable: true,
  styleSheet: MarkdownStyleSheet(
    p: TextStyle(
      fontSize: 18.0,
      color: widget.message.isMine
          ? colors.white
          : isDarkMode
              ? colors.white
              : colors.black,
    ),
  ),
)
```

This approach leads to code duplication and makes it difficult to maintain consistent styling.

## Recommended Approach: Centralized MarkdownTheme

### 1. Create a Central Theme File

Create a new file `lib/theme/markdown_theme.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../colors.dart' as colors;

class MarkdownTheme {
  /// Returns markdown stylesheet for light theme
  static MarkdownStyleSheet lightTheme(BuildContext context) {
    return MarkdownStyleSheet(
      p: TextStyle(fontSize: 18.0, color: colors.black),
      h1: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold, color: colors.black),
      h2: TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold, color: colors.black),
      h3: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold, color: colors.black),
      code: TextStyle(
        backgroundColor: colors.messageBackgroundDarkTheme,
        fontFamily: 'monospace',
        fontSize: 16.0,
      ),
      codeblockDecoration: BoxDecoration(
        color: colors.messageBackgroundDarkTheme,
        borderRadius: BorderRadius.circular(8.0),
      ),
      blockquote: TextStyle(color: colors.blackVariant),
      tableBody: TextStyle(fontSize: 16.0),
      tableHead: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
      a: TextStyle(color: colors.primary, decoration: TextDecoration.underline),
    );
  }

  /// Returns markdown stylesheet for dark theme
  static MarkdownStyleSheet darkTheme(BuildContext context) {
    return MarkdownStyleSheet(
      p: TextStyle(fontSize: 18.0, color: colors.white),
      h1: TextStyle(fontSize: 24.0, fontWeight: FontWeight.bold, color: colors.white),
      h2: TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold, color: colors.white),
      h3: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold, color: colors.white),
      code: TextStyle(
        backgroundColor: colors.messageBackgroundLightTheme,
        fontFamily: 'monospace',
        fontSize: 16.0,
      ),
      codeblockDecoration: BoxDecoration(
        color: colors.messageBackgroundLightTheme,
        borderRadius: BorderRadius.circular(8.0),
      ),
      blockquote: TextStyle(color: colors.whiteVariant),
      tableBody: TextStyle(fontSize: 16.0),
      tableHead: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
      a: TextStyle(color: colors.primaryVariant, decoration: TextDecoration.underline),
    );
  }

  /// Automatically selects appropriate theme based on current brightness
  static MarkdownStyleSheet of(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return isDarkMode ? darkTheme(context) : lightTheme(context);
  }

  /// Creates a custom stylesheet for message bubbles (with custom text color)
  static MarkdownStyleSheet forMessage(BuildContext context, {required Color textColor}) {
    final base = of(context);
    return base.copyWith(
      p: base.p?.copyWith(color: textColor),
      h1: base.h1?.copyWith(color: textColor),
      h2: base.h2?.copyWith(color: textColor),
      h3: base.h3?.copyWith(color: textColor),
    );
  }
}
```

### 2. Usage

#### Basic Usage (Auto-detect Theme)

```dart
MarkdownBody(
  data: content,
  styleSheet: MarkdownTheme.of(context),
  selectable: true,
)
```

#### Custom Color (e.g., in Message Bubbles)

```dart
MarkdownBody(
  data: TextSanitizer.ensureMarkdown(widget.message.content),
  styleSheet: MarkdownTheme.forMessage(
    context,
    textColor: widget.message.isMine ? colors.white : colors.black,
  ),
  selectable: true,
)
```

#### Explicit Theme Selection

```dart
// Force light theme
MarkdownBody(
  data: content,
  styleSheet: MarkdownTheme.lightTheme(context),
  selectable: true,
)

// Force dark theme
MarkdownBody(
  data: content,
  styleSheet: MarkdownTheme.darkTheme(context),
  selectable: true,
)
```

### 3. Update Existing Code

Replace inline `MarkdownStyleSheet` definitions throughout the codebase:

**Before:**
```dart
MarkdownBody(
  data: content,
  styleSheet: MarkdownStyleSheet(
    p: TextStyle(fontSize: 18.0, color: isDarkMode ? colors.white : colors.black),
  ),
  selectable: true,
)
```

**After:**
```dart
MarkdownBody(
  data: content,
  styleSheet: MarkdownTheme.of(context),
  selectable: true,
)
```

## Alternative Approach: ThemeData Extension

For a more Flutter-idiomatic approach, you can extend `ThemeData`:

Create `lib/theme/theme_extensions.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../colors.dart' as colors;

extension ThemeDataExtensions on ThemeData {
  MarkdownStyleSheet get markdownStyleSheet {
    final isDark = brightness == Brightness.dark;
    
    return MarkdownStyleSheet.fromTheme(this).copyWith(
      p: textTheme.bodyLarge?.copyWith(fontSize: 18.0),
      h1: textTheme.headlineLarge,
      h2: textTheme.headlineMedium,
      h3: textTheme.headlineSmall,
      code: TextStyle(
        backgroundColor: isDark 
            ? colors.messageBackgroundLightTheme 
            : colors.messageBackgroundDarkTheme,
        fontFamily: 'monospace',
      ),
      a: TextStyle(
        color: isDark ? colors.primaryVariant : colors.primary,
        decoration: TextDecoration.underline,
      ),
    );
  }
}
```

**Usage:**
```dart
MarkdownBody(
  data: content,
  styleSheet: Theme.of(context).markdownStyleSheet,
  selectable: true,
)
```

## Benefits

1. **Consistency**: All markdown content uses the same styling rules
2. **Maintainability**: Changes to markdown appearance only need to be made in one place
3. **Theme Support**: Automatic dark/light mode switching
4. **Flexibility**: Easy to create variations for specific contexts (e.g., message bubbles)

## Files to Update

To implement centralized markdown styling, update these files:

- `lib/widgets/message_bubble.dart`
- `lib/widgets/sidebar.dart`
- `lib/screens/imprint_modal.dart`
- `lib/screens/privacy_modal.dart`
- `lib/widgets/table_preview.dart`
- `lib/widgets/table_modal.dart`
- `lib/widgets/weblink_preview.dart`

## Customization Options

The `MarkdownStyleSheet` supports many properties:

- `a` - Link styling
- `p` - Paragraph text
- `h1`, `h2`, `h3`, `h4`, `h5`, `h6` - Headers
- `code` - Inline code
- `codeblockDecoration` - Code block container
- `blockquote` - Quoted text
- `em` - Italic text
- `strong` - Bold text
- `del` - Strikethrough text
- `tableBody`, `tableHead` - Table styling
- `listBullet` - Bullet point styling
- `checkbox` - Checkbox styling

Adjust these in `markdown_theme.dart` according to your design requirements.