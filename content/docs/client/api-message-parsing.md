---
title: API Message Parsing
description: Describes the API Message Parsing functionality
tags:
  - Flutter
  - Client
  - Linux
  - Web
  - API Message Parsing
weight: 3
---
# API Message Parsing from CHATU Server

## Overview and Purpose

The CHATU application implements a message parsing system that transforms server responses into structured, type-aware message objects for display in the Flutter UI. This parsing layer serves as the critical bridge between the backend chatbot (Rasa-based) and the frontend presentation.

### Why This Architecture Exists

The message parsing system addresses several key challenges:

1. **Backend Flexibility**: The CHATU server can send various content types (tables, HTML, links, plain text) within a single message structure
2. **Content Type Detection**: The app must automatically identify and handle different content formats without explicit type flags from the server
3. **Rich Media Support**: Beyond plain text, the app needs to render complex structures like data tables, web previews, and sidebar information
4. **Markdown Rendering**: Server responses may contain mixed HTML/Markdown that needs normalization for consistent display

### Important Consequences

This design approach has significant implications:

1. **Client-Side Intelligence**: The app, not the server, decides how to interpret and display content. This means UI changes don't require backend modifications.
2. **Pattern-Based Detection**: Message types are detected through keyword matching and content inspection, which can be fragile if server response formats change.
3. **Threshold Sensitivity**: Detection methods use character thresholds (e.g., checking first 250 characters) for performance, but this assumes content patterns appear early.
4. **Fallback Handling**: Unrecognized or malformed content defaults to plain text rendering, ensuring the app never crashes on unexpected responses.

## API Communication Architecture

### Endpoint and Protocol

**Central File**: `lib/services/api_service.dart`

**Primary Endpoint**:
```dart
backendEndpoint(['webhooks', 'rest', 'webhook'])
```

This is a **stateless REST endpoint** where each request must include the conversation ID (`sender`) to maintain session context server-side. The backend uses this ID to track conversation state in Rasa's tracker store.

### Request Format

```json
{
  "message": "User's message text or command",
  "sender": "unique-conversation-id"
}
```

**Key Details**:
- `message`: Can be natural language or special commands (e.g., `/who`, `/help{"bot":"mentor"}`)
- `sender`: UUID generated client-side when a conversation starts, persisted in Hive
- **No authentication**: The endpoint is open, relying on the sender ID for session isolation

### Response Structure

The server returns an **array of response objects**, allowing multiple bot responses to a single user message:

```json
[
  {
    "custom": {
      "app": true,                    // Flag indicating app-specific formatting
      "bot": "mentor",                // Which bot persona responded
      "message_id": "uuid-v4",        // Unique message identifier
      "markdown": {
        "text": "Response content",   // Main message body
        "buttons": [                  // Optional action buttons
          {
            "title": "Button Label",
            "payload": "/command{json}"
          }
        ]
      },
      "sidebar": {                    // Optional sidebar metadata
        "header": "Section Title",
        "content": [                  // Array of cards
          {
            "img_url": "...",
            "url": "...",
            "card_description": "...",
            "table": { "key": "value" }
          }
        ],
        "column_order": ["key1", "key2"]  // Table column ordering
      }
    }
  }
]
```

**Why This Structure?**
- The `custom.app` field allows the backend to send multiple response formats (web, mobile app, etc.) and let clients filter
- Multiple response objects enable complex interactions (e.g., "Here's an answer" + "Also check this link")
- Sidebar content is optional, supporting both simple Q&A and rich informational responses

## Message Parsing Pipeline

### Detection Flow

**Central File**: `lib/models/message.dart`

The `Message.fromJson()` factory method implements a **cascading detection pattern**:

```dart
String type = 'text';  // Default fallback

if (isWebsitePreviewMessage(content)) {
  type = 'websitepreview';
} else if (isTableMessage(content)) {
  content = convertTable(content);
  type = 'table';
} else if (isHtmlContentMessage(content)) {
  content = extractHtml(content);
  type = 'html';
} else if (isWeblinkMessage(content)) {
  type = 'weblink';
}
```

**Why This Order Matters**:
1. Most specific patterns checked first (website preview has unique markers)
2. Table detection before general HTML (tables are a subset of HTML)
3. Generic weblink detection last (catches any remaining HTTP links)

### Detection Methods Explained

#### 1. Table Detection
```dart
static bool isTableMessage(String text) {
  return containsKeyword(text, 
    'frame--type-table',                    // Server-added class marker
    '<table border="1" class="dataframe">', // Pandas DataFrame HTML
    threshold: 1500
  );
}
```

**Why 1500 character threshold?**
- Tables can have lengthy headers/metadata before the `<table>` tag
- Checking only first 250 chars might miss the table marker
- 1500 provides safety margin while keeping performance reasonable

**Table Conversion Process**:
The `convertTable()` method:
1. Extracts the table title from `<h1>`, `<h2>`, or `<h3>` tags
2. Parses HTML table structure into rows/columns
3. Converts to Markdown table format for `flutter_markdown` rendering
4. Preserves links within table cells as Markdown links

#### 2. HTML Content Detection
```dart
static bool isHtmlContentMessage(String text) {
  return containsKeyword(text, 
    'Vorschau:  \n <div',  // German
    'Preview:  \n <div',   // English
    threshold: 250
  );
}
```

**Language-Aware Detection**:
The server prefixes HTML content with "Vorschau:" or "Preview:" depending on the conversation's language setting. The detection method checks for both to remain language-agnostic.

**Note**: Messages detected as `type: 'html'` are currently **discarded** (see line in `api_service.dart`):
```dart
if (message.type != "html") {
  messages.add(message);
} else {
  print("discarding message of type ${message.type}");
}
```
This suggests HTML rendering is planned but not yet implemented.

#### 3. Website Preview Detection
```dart
static bool isWebsitePreviewMessage(String text) {
  return containsKeyword(text, "Vorschau:", "Preview:", threshold: 250);
}
```

This detects when the server sends a link with metadata (title, description, favicon) for rich preview rendering.

#### 4. Weblink Detection
```dart
static bool isWeblinkMessage(String text) {
  return containsKeyword(text, "http", "http", threshold: 250);
}
```

**Broad Catch-All**:
This is the most permissive detector, catching any message with "http" in the first 250 characters. It assumes standard markdown link format: `[text](http://url)`.

### Helper Function: containsKeyword

```dart
static bool containsKeyword(String text, String wordA, String wordB, 
    {bool mustContainBoth = false, int threshold = -1}) {
  String relevantText = text;
  if (threshold > 0) {
    relevantText = text.substring(0, min(text.length, threshold));
  }
  
  int indexA = relevantText.indexOf(wordA);
  int indexB = relevantText.indexOf(wordB);

  if (mustContainBoth) {
    return (indexA != -1 && indexB != -1);
  } else {
    return (indexA + indexB) != -2;  // At least one found
  }
}
```

**Semantics**: 
- If neither word is found, `indexA == -1` and `indexB == -1`, so `indexA + indexB == -2`
- If at least one is found, the sum will be greater than -2
- This allows OR logic without explicit boolean operators

## Adding New Message Types

### Step-by-Step Process

**Step 1**: Create detection method in `lib/models/message.dart`

```dart
static bool isVideoMessage(String text) {
  return containsKeyword(text, 
    '<video',           // HTML5 video tag
    'youtube.com',      // YouTube embeds
    threshold: 500      // Videos might have intro text
  );
}
```

**Step 2**: Add extraction/conversion logic (if needed)

```dart
static String extractVideoUrl(String text) {
  RegExp regex = RegExp(r'(https?://[^\s]+(?:youtube\.com|vimeo\.com)[^\s]+)');
  Match? match = regex.firstMatch(text);
  return match?.group(0) ?? text;
}
```

**Step 3**: Integrate into `Message.fromJson()` parsing cascade

```dart
if (isWebsitePreviewMessage(content)) {
  type = 'websitepreview';
} else if (isVideoMessage(content)) {      // Add before generic checks
  content = extractVideoUrl(content);
  type = 'video';
} else if (isTableMessage(content)) {
  // ... existing logic
}
```

**Step 4**: Create display widget in `lib/widgets/`

```dart
// lib/widgets/video_preview.dart
class VideoPreview extends StatelessWidget {
  final String videoUrl;
  
  @override
  Widget build(BuildContext context) {
    // Implement video player or iframe embed
  }
}
```

**Step 5**: Add rendering case in `lib/widgets/message_bubble.dart`

```dart
if (widget.message.type == "table")
  TablePreview(markdownTable: widget.message.content)
else if (widget.message.type == "video")          // New case
  VideoPreview(videoUrl: widget.message.content)
else if (widget.message.type == "weblink")
  WeblinkPreview(content: widget.message.content)
else
  MarkdownBody(data: widget.message.content)
```

### Design Considerations for New Types

1. **Detection Specificity**: More specific detectors should appear earlier in the cascade
2. **Performance**: Keep thresholds as low as possible while maintaining accuracy
3. **Fallback Safety**: Extraction methods should return original content if parsing fails
4. **Type Naming**: Use descriptive lowercase type strings (e.g., 'video', not 'vid' or 'VIDEO')

## Text Sanitization Layer

**Central File**: `lib/utils/text_sanitizer.dart`

### Purpose

The `TextSanitizer.ensureMarkdown()` method **normalizes mixed HTML/Markdown content** before passing it to the `flutter_markdown` renderer. This is necessary because:

1. The server may send HTML tags in responses
2. `MarkdownBody` widget expects Markdown, not HTML
3. Some HTML constructs (like `<br>`) don't render properly in Markdown

### Conversion Rules

```dart
// Bold: <b>, <strong> → **text**
result.replaceAllMapped(
  RegExp(r'<(b|strong)>(.*?)</(b|strong)>', caseSensitive: false, dotAll: true),
  (match) => '**${match.group(2)}**'
);

// Italic: <i>, <em> → *text*
result.replaceAllMapped(
  RegExp(r'<(i|em)>(.*?)</(i|em)>', caseSensitive: false, dotAll: true),
  (match) => '*${match.group(2)}*'
);

// Code: <code> → `text`
result.replaceAllMapped(
  RegExp(r'<code>(.*?)</code>', caseSensitive: false, dotAll: true),
  (match) => '`${match.group(1)}`'
);

// Links: <a href="url">text</a> → [text](url)
result.replaceAllMapped(
  RegExp(r'<a[^>]*href=["' + "'" + r']([^"' + "'" + r']+)["' + "'" + r'][^>]*>(.*?)</a>'),
  (match) => '[${match.group(2)}](${match.group(1)})'
);

// Line breaks: <br>, <br/> → double space + newline (Markdown hard break)
result.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '  \n');

// Paragraphs: <p>text</p> → text with surrounding newlines
result.replaceAllMapped(
  RegExp(r'<p>(.*?)</p>', caseSensitive: false, dotAll: true),
  (match) => '\n${match.group(1)}\n'
);
```

### When Sanitization Runs

The sanitizer is called in **two places**:

1. **Message Bubble** (`message_bubble.dart`):
```dart
MarkdownBody(
  data: TextSanitizer.ensureMarkdown(widget.message.content),
  // ...
)
```

2. **Sidebar** (`sidebar.dart`):
```dart
MarkdownBody(
  data: TextSanitizer.ensureMarkdown(message!.sidebarHeader!),
  // ...
)
```

**Not** applied to:
- Table content (already converted to pure Markdown)
- HTML messages (currently discarded)
- Weblink previews (use raw content for metadata extraction)

## Sidebar Content Parsing

Sidebar data is optional and provides **structured supplementary information** for bot responses.

### Sidebar Structure

```json
"sidebar": {
  "header": "Markdown-formatted title",
  "content": [
    {
      "img_url": "https://example.com/image.jpg",
      "url": "https://example.com/resource",
      "card_description": "Markdown description",
      "table": {
        "Field 1": "Value 1",
        "Field 2": "Value 2"
      }
    }
  ],
  "column_order": ["Field 1", "Field 2"]  // Controls table column order
}
```

### SidebarCard Model

**File**: `lib/models/sidebar_card.dart`

```dart
@HiveType(typeId: 3)
class SidebarCard {
  @HiveField(0) final String? imgUrl;
  @HiveField(1) final String? url;
  @HiveField(2) final String? cardDescription;
  @HiveField(3) final Map<String, dynamic>? table;
}
```

**Design Notes**:
- All fields are nullable (cards can be image-only, text-only, etc.)
- `table` is a flat key-value map, not a 2D array
- Multiple cards in `content` array allow for list-style sidebar displays

### Column Order Feature

The `column_order` field solves a critical problem: **JSON objects don't guarantee key order**, but table columns need consistent ordering across multiple cards.

**Without column_order**:
```
| Name | Age | City |  ← Card 1
| City | Name | Age |  ← Card 2 (random order!)
```

**With column_order**:
```dart
"column_order": ["Name", "Age", "City"]
```
All cards render columns in this specified order, regardless of JSON key order.

**Implementation** (`sidebar.dart`):
```dart
List<String> sortedKeys;
if (columnOrder != null && columnOrder.isNotEmpty) {
  // Use provided order for keys that exist
  sortedKeys = columnOrder.where((key) => allKeys.contains(key)).toList();
  
  // Add any remaining keys alphabetically
  List<String> remainingKeys = allKeys
      .where((key) => !sortedKeys.contains(key))
      .toList()..sort();
  sortedKeys.addAll(remainingKeys);
} else {
  // Fallback: alphabetical
  sortedKeys = allKeys.toList()..sort();
}
```

## Best Practices

### 1. Detection Method Design
- **Keep thresholds minimal**: Only increase if false negatives occur
- **Test edge cases**: Empty strings, very short messages, malformed HTML
- **Log discarded messages**: Help identify unexpected server responses

### 2. Content Extraction
- **Always provide fallbacks**: Return original content if regex fails
- **Validate extracted data**: Check for null/empty before using
- **Preserve user data**: Never silently drop content

### 3. Performance Considerations
- **Lazy parsing**: Only parse content when needed (e.g., table conversion on-demand)
- **Avoid redundant processing**: Check `message.type` before applying transformations
- **Limit regex complexity**: Complex patterns slow down message rendering

### 4. Error Handling
```dart
try {
  final message = Message.fromJson(messageId, customMarkdown, customSidebar, owner);
  messages.add(message);
} catch (e) {
  print("Failed to parse message: $e");
  // Continue processing other messages
}
```

## Troubleshooting

### Messages Not Rendering
**Symptom**: Blank message bubbles or missing content

**Possible Causes**:
1. Detection method returning false positives → wrong type assigned
2. Extraction regex failing silently → empty content string
3. HTML type being discarded → check console for "discarding message of type html"

**Debug Approach**:
```dart
print("Message type: ${message.type}");
print("Content length: ${message.content.length}");
print("First 100 chars: ${message.content.substring(0, min(100, message.content.length))}");
```

### Tables Not Converting
**Symptom**: Raw HTML table tags visible in chat

**Check**:
1. Does content contain table markers within threshold?
2. Is `convertTable()` being called?
3. Does table HTML have expected structure (`<table>`, `<tr>`, `<td>`)?

**Test Locally**:
```dart
String testHtml = '''<table border="1" class="dataframe">...</table>''';
print(Message.convertTable(testHtml));
```

### Sidebar Not Appearing
**Symptom**: Sidebar button doesn't appear or shows empty

**Verify**:
```dart
print("Sidebar cards: ${message.sidebarCards?.length ?? 0}");
print("Sidebar header: ${message.sidebarHeader}");
```

The sidebar only appears if:
- `sidebarCards` is non-null AND non-empty, OR
- `sidebarHeader` is non-null AND non-empty

### Server Response Validation
If messages aren't parsing correctly, inspect the raw server response:

```dart
// In api_service.dart
print("Raw server response:");
print(response.body);

for (var item in jsonResponse) {
  print("Response item structure:");
  print(jsonEncode(item));
}
```

## Server-Side Integration Notes

### Expected Server Behavior

For the parsing to work correctly, the CHATU server must:

1. **Always include `custom.app: true`** for app-formatted responses
2. **Provide `bot` identifier** (mentor, mts, sekretariat, smalltalk, studyprograms)
3. **Use consistent content markers** (e.g., always prefix HTML with "Preview:")
4. **Generate unique `message_id`** for each response (used for feedback/ratings)

### Language Detection Triggers

The app watches for specific server responses to auto-switch language:

```dart
if (message.content.startsWith('Wir werden ab jetzt auf deutsch')) {
  setLanguage('de');
} else if (message.content.startsWith("We'll talk to you in english")) {
  setLanguage('en');
}
```

**Important**: These strings are **hardcoded** in `api_service.dart`. Server must send exact matches.

### Feedback Endpoint

User ratings (upvote/downvote) are sent back to the server:

```dart
Future<void> sendFeedback(String messageId, String conversationId, String feedbackMessage) async {
  await http.post(
    backendEndpoint(['webhooks', 'rest', 'webhook']),
    body: jsonEncode({
      'message': "/feedback_${feedbackMessage}{\"message_id\":\"${messageId}\"}",
      'sender': conversationId
    }),
  );
}
```

The server receives commands like:
- `/feedback_good{"message_id":"uuid"}`
- `/feedback_bad{"message_id":"uuid"}`

This allows the backend to track message quality for model improvement.
