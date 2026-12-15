---
title: Layout and UI Components
description: Describes the Layout and UI components
tags:
  - Flutter
  - Client
  - Linux
  - Web
  - Layout and UI Components
weight: 4
---
# Layout and UI Components

## Overview and Purpose

The CHATU application implements a **responsive three-column desktop layout** that gracefully adapts to mobile devices through a drawer-based navigation system. This architecture prioritizes:

1. **Desktop-First Experience**: Optimized for students and staff working on laptops/desktops
2. **Information Density**: Multiple information panels visible simultaneously for efficient multitasking
3. **Progressive Disclosure**: Mobile users access sidebars on-demand rather than always-visible
4. **User Control**: Resizable sidebar allows personalization of workspace

### Design Philosophy

The layout design reflects the app's primary use case: **student advisory conversations** where users may need to:
- Reference previous questions (left sidebar)
- Engage in conversation (center chat)
- View structured data like course requirements or deadlines (right sidebar)

### Architectural Consequences

This layout approach has important implications:

1. **No External State Management**: The app uses built-in Flutter state (setState, ValueNotifier) rather than Provider/Bloc/Riverpod. This keeps dependencies minimal but requires careful state lifting.

2. **Performance Optimization**: The sidebar width uses `ValueNotifier` to avoid unnecessary rebuilds during drag-resize operations—a critical optimization that prevents the entire widget tree from rebuilding on every pixel change.

3. **Responsive Complexity**: Three columns with different visibility rules create complex breakpoint logic. The code must carefully manage what's shown as columns vs. drawers.

4. **Drawer Synchronization**: When content is shown in a drawer (mobile), state must sync with the main widget tree (desktop) to maintain consistency.

## Main Layout Architecture

### File Structure

**Central File**: `lib/screens/home_page.dart`

This is the **root layout controller** that orchestrates:
- Responsive breakpoint calculations
- Column visibility logic
- State management for conversations, messages, and sidebar selection
- Drawer opening/closing synchronization

### Three-Column Layout Model

```
┌──────────────┬───────────────────────┬──────────────┐
│   Navbar     │    Chat Area          │   Sidebar    │
│   (300px)    │    (flexible)         │  (variable)  │
│              │                       │              │
│  - Logo      │  - Messages           │  - Header    │
│  - New Chat  │  - Typing             │  - Table Btn │
│  - Conv List │  - Input Field        │  - Cards     │
│  - Settings  │  - Bot Mentions       │              │
└──────────────┴───────────────────────┴──────────────┘
```

**Width Constants**:
```dart
const double navbarWidth = 300.0;    // Fixed, left column
const double minChatWidth = 385.0;   // Minimum for usable chat
// sidebarWidth is variable (200-600px, default 300px)
```

### Responsive Breakpoint Logic

The visibility of columns is determined by **cumulative width requirements**:

```dart
final double totalWidth = constraints.maxWidth;

// Right sidebar shows when there's enough space for all three columns
final bool showRightSidebar = hasSidebarContent && 
    _isSidebarVisible &&
    totalWidth >= (navbarWidth + minChatWidth + sidebarWidth);

// Left navbar shows when there's space for navbar + chat
final bool showNavbar = totalWidth >= (navbarWidth + minChatWidth);
```

**Collapse Order** (as screen narrows):
1. **Right sidebar collapses first** → becomes end drawer
2. **Left navbar collapses second** → becomes drawer
3. **Chat area remains** → always visible (it's the core functionality)

**Why This Order?**
- Chat is the primary interface; it must always be accessible
- Sidebar is supplementary; users can survive without it on-screen
- Navbar provides navigation; important but not needed constantly during conversation

### Mobile/Drawer Mode

When columns don't fit, they become Material drawers:

```dart
drawer: !showNavbar
    ? Drawer(
        width: constraints.maxWidth * 0.8,  // 80% of screen
        child: Navbar(/* ... */)
      )
    : null,

endDrawer: (!showRightSidebar && hasSidebarContent)
    ? Drawer(
        width: constraints.maxWidth * 0.8,
        child: RightSidebar(/* ... */)
      )
    : null,
```

**Important Detail**: Drawers are 80% of screen width (not full-width) to:
- Leave visible chat area behind (user knows they're in an overlay)
- Allow tap-outside-to-close behavior
- Provide visual consistency with Material Design patterns

### Drawer State Synchronization

A critical feature is the `onEndDrawerChanged` callback:

```dart
Scaffold(
  onEndDrawerChanged: (isOpened) {
    if (!isOpened && !showRightSidebar) {
      setState(() {
        _isSidebarVisible = false;
        _selectedMessageForSidebar = null;
      });
    }
  },
)
```

**Why This Matters**:
When users close the drawer by tapping outside (not using the button), the internal state `_isSidebarVisible` must sync. Without this, reopening the drawer would show stale content or fail to open at all.

## Left Column: Navigation Bar

### Component Architecture

**Central File**: `lib/widgets/navbar.dart`

The navbar is a **stateless widget** that receives all state and callbacks from `HomePage`. This promotes:
- Single source of truth (state lives in HomePage)
- Testability (navbar behavior is purely functional)
- Reusability (same widget used for drawer and column)

### Visual Hierarchy

```
┌─────────────────────┐
│      Logo Image     │  ← Branding (larger on desktop, smaller in drawer)
├─────────────────────┤
│  [+ New Convo Btn]  │  ← Primary action (outlined, icon + text)
├─────────────────────┤
│  📁 Conversation 1  │  ← List of conversations (scrollable)
│    📌 Pinned Msg 1  │  ← Nested pinned messages (indented)
│    📌 Pinned Msg 2  │
│  📁 Conversation 2  │
│  📁 Conversation 3  │
│       ...           │
├─────────────────────┤
│  ⚙️  Settings       │  ← Footer actions (fixed at bottom)
│  📊 Statistics      │
│  ⚖️  Imprint        │
└─────────────────────┘
```

### Conversation List Item Design

Each conversation is a `ListTile` with:

1. **Leading Icon**: `Icons.forum`
2. **Title**: Conversation name (user-set) or formatted timestamp
3. **Background Color**: Highlighted if active (`colors.primary`)
4. **Trailing Elements**:
   - **Pinned Message Badge** (if any exist):
     ```dart
     Container(
       padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
       decoration: BoxDecoration(
         color: isSelected ? colors.primaryVariant : colors.messageBackground,
         borderRadius: BorderRadius.circular(12),
       ),
       child: Row([
         Icon(Icons.bookmark, size: 16),
         Text(count.toString()),
       ]),
     )
     ```
   - **More Options Menu**: Rename, Delete

### Pinned Messages Nesting

Pinned messages appear **directly below their parent conversation** when that conversation is active:

```dart
Column(
  children: [
    ListTile(/* Conversation */),
    if (isSelected && pinnedMessages.isNotEmpty)
      ...pinnedMessages.map((message) => _buildPinnedMessage(context, message)),
  ],
)
```

**Design Rationale**:
- Keeps pinned messages contextually grouped with their conversation
- Only shows for active conversation to reduce visual clutter
- Indented (margin-left: 32px) to indicate hierarchy
- Smaller font size (12pt vs 14pt) to differentiate from conversations

**Pinned Message Actions**:
```dart
PopupMenuButton(
  items: [
    'rename' → Opens text field dialog
    'unpin' → Removes from pinned list (destructive, shown in red)
  ]
)
```

### Props and Callbacks

The Navbar receives 15+ props—a sign of its central role in app navigation:

```dart
Navbar({
  // Data
  required List<Conversation> conversations,
  required Conversation? activeConversation,
  
  // Settings
  required String currentTheme,
  required String currentLocale,
  
  // Conversation Management
  required VoidCallback onNewConversation,
  required Function(Conversation) onSelectConversation,
  required Function(Conversation) onDeleteConversation,
  required Function(Conversation, String) onRenameConversation,
  
  // Pinned Message Management
  required Function(Message) onSelectPinnedMessage,
  required Function(Message) onUnpinMessage,
  required Function(Message, String) onRenamePinnedMessage,
  
  // System Actions
  required Function(String) setTheme,
  required Function(String) setLanguage,
  required Function deleteAllMessagesAndSettings,
  required VoidCallback launchChaTUStatsURL,
  
  // UI State
  required bool widescreen,  // Controls header padding
})
```

**Why So Many Props?**
The Navbar is essentially the **control panel** for the entire app. It needs access to most app-level functions because users expect to:
- Switch conversations from anywhere
- Adjust settings without losing context
- Access pinned messages regardless of current chat state

## Chat Area: Center Column

### Component Architecture

**Central File**: `lib/widgets/chat.dart`

The chat is the **most stateful component** in the app, managing:
- Message list scrolling (with `ItemScrollController`)
- Input field text
- Input history navigation (up/down arrows)
- Bot mention chip selection
- Button click handling

### Layout Structure

```dart
Stack(
  children: [
    // Messages list (fills available space)
    Positioned(
      top: 0, left: 0, right: 0,
      bottom: 82,  // Reserve space for input area
      child: ScrollablePositionedList.builder(
        reverse: true,  // Newest messages at bottom
        // ...
      ),
    ),
    
    // Input area (fixed at bottom)
    Positioned(
      left: 0, right: 0, bottom: 0,
      child: Container(/* Input field */),
    ),
  ],
)
```

**Why Stack Instead of Column?**
- Input area must stay visible while scrolling messages
- Keyboard appearance on mobile pushes input up (Stack handles this naturally)
- Fixed 82px ensures input never gets clipped by message overflow

### Message List Implementation

Uses `scrollable_positioned_list` package for **scroll-to-message** functionality:

```dart
ScrollablePositionedList.builder(
  itemScrollController: _itemScrollController,
  reverse: true,  // Chat convention: newest at bottom
  itemCount: messages.length + (isTyping ? 1 : 0),
  itemBuilder: (context, index) {
    if (isTyping && index == 0) return TypingIndicator();
    
    final message = messages[messageIndex];
    return Column([
      MessageBubble(message: message),
      if (message.buttons?.isNotEmpty)
        ButtonResponseWidget(buttons: message.buttons!),
    ]);
  },
)
```

**Reverse Layout Explained**:
- `reverse: true` means index 0 is at the **bottom** of the screen
- New messages insert at index 0, automatically appearing at bottom
- Scrolling "up" in the list goes to higher indices (older messages)
- This is standard for chat UIs (Slack, WhatsApp, iMessage all use this)

### Input History Navigation

A unique feature: users can navigate previous inputs with arrow keys:

```dart
RawKeyboardListener(
  onKey: (event) {
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _navigateHistory(up: true);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _navigateHistory(up: false);
    }
  },
  // ...
)

void _navigateHistory({required bool up}) {
  if (up) {
    _historyIndex = (_historyIndex + 1).clamp(0, _inputHistory.length - 1);
  } else {
    _historyIndex = (_historyIndex - 1).clamp(-1, _inputHistory.length - 1);
  }
  
  _controller.text = _historyIndex >= 0 ? _inputHistory[_historyIndex] : "";
}
```

**Design Inspiration**: Terminal/command line UX
- Up arrow → navigate backwards in history (older commands)
- Down arrow → navigate forwards in history (newer commands)
- Down past newest → clears input (`_historyIndex = -1`)

**Storage**: In-memory list only (not persisted to storage)

### Bot Mention Chips

Users can "mention" specific bots to route their question:

```dart
IconButtonDropdownChips(
  allItems: [
    MenuItem('@mentor', Icons.psychology),
    MenuItem('@mts', Icons.swap_horiz),
    MenuItem('@sekretariat', Icons.assignment),
    MenuItem('@smalltalk', Icons.mood),
    MenuItem('@studyprograms', Icons.menu_book),
  ],
  selectedItems: [],
  addItem: (value) => setState(() => selectedItems.add(value)),
)
```

**Rendered Above Input**:
```dart
Wrap(
  spacing: 8.0,
  children: selectedItems.map((item) => 
    Chip(
      avatar: Icon(item.icon),
      label: Text(item.value),
      deleteIcon: Icon(Icons.close),
      onDeleted: () => _removeItem(item),
    )
  ).toList(),
)
```

**Message Construction**:
```dart
final fullMessage = (selectedItems.map((i) => i.value).join(' ') + 
                     ' ' + 
                     _controller.text.trim()).trim();

// Example: "@mentor @sekretariat What are office hours?"
```

**Auto-Selection from URL**:
```dart
final bot = "@${widget.queryParameters['bot']}";
if (allItems.any((item) => item.value == bot)) {
  _addItem(bot);
}
```
This allows URLs like `https://chatu.example.com/?bot=mentor` to pre-select a bot.

### Scroll-to-Message Function

Exposed through `GlobalKey<ChatState>`:

```dart
void scrollToMessage(int index) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _itemScrollController.scrollTo(
      index: index,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeOut
    );
  });
}
```

**Used By**:
1. **Pinned Message Selection**: When user taps pinned message in navbar, chat scrolls to that message
2. **Button Clicks**: After sending message via button, scroll to newest message
3. **New Messages**: Auto-scroll to bottom when bot responds

## Message Bubble Component

### Architecture and Composition

**Central File**: `lib/widgets/message_bubble.dart`

The message bubble is a **highly composed widget** with multiple sub-components:

```
┌─────────────────────────────────────────────────┐
│  👤 [Avatar]  ┌───────────────────────────────┐ │
│               │  Message Content              │ │
│               │  (Text/Table/Link)            │ │
│               ├───────────────────────────────┤ │
│               │ 🕐 12:34 [🔖][👍][👎][📋][⚡] │ │
│               └───────────────────────────────┘ │
└─────────────────────────────────────────────────┘
```

### Layout Strategy

```dart
FractionallySizedBox(
  widthFactor: 0.9,  // Max 90% of available width
  child: Row(
    mainAxisAlignment: message.isMine 
        ? MainAxisAlignment.end      // User messages: right-aligned
        : MainAxisAlignment.start,   // Bot messages: left-aligned
    children: [
      if (!message.isMine) CircleAvatar(/* Bot Avatar */),
      Flexible(
        child: Container(/* Message Bubble */),
      ),
    ],
  ),
)
```

**Why 90% Width Limit?**
- Prevents extremely long messages from spanning full screen
- Creates visual breathing room on opposite side
- Improves readability (lines shouldn't exceed ~80 characters)
- Maintains chat aesthetic (bubbles appear to "float")

### Avatar Design

Bot messages show an **interactive avatar**:

```dart
GestureDetector(
  onTap: () => widget.onMessageSend('/help{"bot":"${message.owner}"}', isHidden: true),
  child: CircleAvatar(
    radius: 20,
    backgroundColor: colors.primary,
    child: Icon(message.icon(), size: 30),
  ),
)
```

**Icon Mapping** (from `message.dart`):
```dart
IconData icon() {
  return switch (owner) {
    'mentor' => Icons.psychology,
    'mts' => Icons.swap_horiz,
    'sekretariat' => Icons.assignment,
    'smalltalk' => Icons.mood,
    'studyprograms' => Icons.menu_book,
    _ => Icons.person,
  };
}
```

**Interaction**: Tapping avatar sends `/help{"bot":"..."}` command, which triggers the bot to introduce itself.

### Content Rendering by Type

The bubble content changes based on `message.type`:

```dart
if (message.type == "table")
  TablePreview(markdownTable: message.content)
else if (message.type == "weblink")
  WeblinkPreview(content: message.content, proxyUrl: proxyUrl)
else
  MarkdownBody(
    data: TextSanitizer.ensureMarkdown(message.content),
    // ...
  )
```

**Note**: HTML type is filtered out in `api_service.dart` before reaching this point.

### Action Button Row

The footer row packs **5-7 interactive buttons** depending on message type:

```dart
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Text(formattedTime),  // Left side
    Row([                 // Right side
      if (!message.isMine) _buildIconButton(/* Pin */),
      if (!message.isMine) _buildIconButton(/* Upvote */),
      if (!message.isMine) _buildIconButton(/* Downvote */),
      _buildIconButton(/* Copy */),
      if (message.sidebarCards != null) _buildIconButton(/* Sidebar */),
    ]),
  ],
)
```

**Button States**:
- **Pin**: Outline icon → Filled icon when pinned, changes to `colors.primary`
- **Upvote**: Outline thumb → Filled thumb when upvoted, `colors.green`
- **Downvote**: Outline thumb → Filled thumb when downvoted, `colors.primary`
- **Sidebar**: Outline sidebar icon → Filled icon when selected, shows **badge count** of cards

### Sidebar Badge Implementation

A unique visual indicator shows how many sidebar cards exist:

```dart
_buildIconButton(
  isSelectedForSidebar ? Icons.view_sidebar : Icons.view_sidebar_outlined,
  tooltip,
  null,  // No snackbar on click
  () => widget.onMessageSelectedForSidebar(message),
  color: isSelectedForSidebar ? colors.green : null,
  count: message.sidebarCards?.length
)

// In _buildIconButton:
if (count != null && count > 0) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: colors.primaryVariant,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row([
      Icon(icon, size: 16, color: Colors.white),
      SizedBox(width: 4),
      Text(count > 99 ? '99+' : count.toString()),
    ]),
  );
}
```

This "pill badge" design:
- Clearly communicates available sidebar content
- Shows count without requiring user to open sidebar
- Limits to "99+" to prevent layout overflow with huge numbers

## Special Message Widgets

### Table Preview

**File**: `lib/widgets/table_preview.dart`

**Purpose**: Show a **truncated version** of large tables inline, with option to expand.

**Truncation Rules**:
```dart
const int maxRows = 4;     // Show header + 3 data rows
const int maxCols = 4;     // Show first 3 columns + "..."
const int maxCellLength = 20;  // Truncate long cell text to 20 chars
```

**Truncation Process**:
1. Parse markdown table into rows
2. Check if `rows.length > maxRows` or `cols.length > maxCols`
3. If yes, slice to limits and add "..." indicators
4. Keep header row intact
5. Preserve separator row (`| --- | --- |`)

**Visual Indicators**:
- Last column header becomes "..." if columns are truncated
- Last row becomes all "..." if rows are truncated
- Cell text gets "…" suffix if truncated (using `\u2026` ellipsis character)

**Expand Behavior**:
```dart
GestureDetector(
  onTap: () => TableModal.show(context, widget.markdownTable, colCount: colCount),
  child: Column([
    Text("Table Preview"),
    MarkdownBody(data: tablePreviewMarkdown),
    Text("Tap on the table to view full contents"),
  ]),
)
```

The entire preview area is tappable, opening a full-screen modal with:
- Horizontal scrolling (for wide tables)
- Vertical scrolling (for tall tables)
- Proper column alignment
- Preserved markdown links in cells

### Weblink Preview

**File**: `lib/widgets/weblink_preview.dart`

**Purpose**: Fetch and display **rich link previews** (like Slack/Discord link unfurling).

**Data Fetching**:
```dart
Future<Map<String, String>> _fetchWebsiteData(String url) async {
  final response = await http.get(Uri.parse(url));
  var document = html.parse(response.body);
  
  return {
    'title': document.head?.querySelector('title')?.text ?? '',
    'description': document.head
        ?.querySelector('meta[name="description"]')
        ?.attributes['content'] ?? '',
    'favicon': document.head
        ?.querySelector('link[rel="icon"]')
        ?.attributes['href'] ?? '',
  };
}
```

**Rendered Output**:
```
┌─────────────────────────────┐
│ [Favicon] Website Title     │
│ Meta description text...    │
│ https://example.com/path    │  ← Clickable link
│                             │
│ Additional message content  │
└─────────────────────────────┘
```

**Proxy Support**:
The widget accepts an optional `proxyUrl` prop:
```dart
var url = _url;
if (widget.proxyUrl != null && widget.proxyUrl!.isNotEmpty) {
  url = widget.proxyUrl! + "?url=" + _url;
}
```

This allows the app to route requests through a proxy to:
- Bypass CORS restrictions
- Scrape websites that block direct client requests
- Log link accesses server-side

**Fallback Handling**:
```dart
Image.network(
  favicon,
  errorBuilder: (context, error, stackTrace) =>
    Image.asset('assets/favicon.png', width: 48, height: 48),
)
```

If the favicon fails to load, falls back to the CHATU logo.

### Button Response Widget

**File**: `lib/widgets/button_response_widget.dart`

**Purpose**: Render **quick-reply buttons** sent by the bot for common actions.

**Layout Strategy**:
```dart
ConstrainedBox(
  constraints: BoxConstraints(maxWidth: maxWidth * 0.75),
  child: Column(
    children: buttons.map((button) => 
      ElevatedButton(
        onPressed: () => onButtonClick(button),
        child: Text(button.title, overflow: TextOverflow.ellipsis),
      )
    ).toList(),
  ),
)
```

**Text Truncation Detection**:
```dart
final TextPainter textPainter = TextPainter(
  text: TextSpan(text: button.title),
  maxLines: 1,
)..layout();

const double buttonPadding = 64.0;  // Estimated button padding
bool willTextTruncate = textPainter.width > (maxWidth - buttonPadding);

if (willTextTruncate) {
  return Tooltip(
    message: button.title,  // Show full text on hover
    child: buttonWidget,
  );
}
```

This **predictive tooltip** shows the full button text before the user hovers, improving UX for long button labels.

**Button Click Behavior**:
Buttons send their `payload` (not `title`) to the server:
```dart
onButtonClick(button) {
  _clearButtons();  // Remove buttons from UI
  widget.onMessageSend(button.payload, displayText: button.title);
}
```

Example:
- User sees button: "View course requirements"
- Clicking sends: `/get_requirements{"course_id":"CS101"}`
- Chat displays: "View course requirements" (the title)

## Right Sidebar: Information Panel

### Component Architecture

**Central File**: `lib/widgets/sidebar.dart`

The sidebar is a **stateless widget** that renders structured supplementary information for bot messages.

### Layout Structure

```dart
Column(
  children: [
    // Fixed header (if present)
    if (message.sidebarHeader != null)
      MarkdownBody(data: message.sidebarHeader!),
    
    // Fixed table button (if any card has table data)
    if (hasAnyTableData)
      OutlinedButton.icon(
        onPressed: () => TableModal.show(context, markdownTable),
        icon: Icon(Icons.table_chart),
        label: Text("Show Table"),
      ),
    
    // Scrollable card list (fills remaining space)
    Expanded(
      child: ListView.builder(
        itemCount: message.sidebarCards!.length,
        itemBuilder: (context, index) => _buildSidebarCard(card),
      ),
    ),
  ],
)
```

**Why This Layout?**
- Header and table button are **contextual controls** that should always be visible
- Card list can be arbitrarily long, so it gets the expandable section
- Users can scroll cards while keeping header/button accessible

### Card Rendering Logic

Cards have **flexible content** (image, URL, text, table) and render differently based on what's present:

```dart
Widget _buildSidebarCard(SidebarCard card) {
  final hasImage = card.imgUrl != null && card.imgUrl!.isNotEmpty;
  final hasUrl = card.url != null && card.url!.isNotEmpty;
  final hasDescription = card.cardDescription != null;
  
  // Case 1: Image card (with optional URL + description)
  if (hasImage) {
    return Card(
      child: InkWell(
        onTap: hasUrl ? () => _launchUrl(card.url!) : null,
        child: Column([
          Image.network(imgUrl),
          if (hasDescription) Padding(child: MarkdownBody(...)),
          if (hasUrl) Text(card.url, style: linkStyle),
        ]),
      ),
    );
  }
  
  // Case 2: URL-only card
  if (hasUrl) {
    return Card(
      child: InkWell(
        onTap: () => _launchUrl(card.url!),
        child: Column([
          if (hasDescription) MarkdownBody(...),
          Text(card.url, style: linkStyle),
        ]),
      ),
    );
  }
  
  // Case 3: Text-only card
  if (hasDescription) {
    return Card(
      child: MarkdownBody(data: card.cardDescription!),
    );
  }
  
  // Case 4: Empty card (shouldn't happen, but handle gracefully)
  return SizedBox.shrink();
}
```

### Table Aggregation Feature

When multiple sidebar cards contain `table` data, they're **combined into a single table**:

```dart
String _convertAllTablesToMarkdown(List<SidebarCard> cards, List<String>? columnOrder) {
  // 1. Collect all table maps
  List<Map<String, dynamic>> tableMaps = cards
      .where((card) => card.table != null)
      .map((card) => card.table!)
      .toList();
  
  // 2. Determine column order
  Set<String> allKeys = {};
  for (var tableMap in tableMaps) {
    allKeys.addAll(tableMap.keys);
  }
  
  List<String> sortedKeys;
  if (columnOrder != null) {
    // Use provided order, then alphabetical for remaining
    sortedKeys = columnOrder.where((key) => allKeys.contains(key)).toList();
    sortedKeys.addAll(allKeys.where((key) => !sortedKeys.contains(key))..sort());
  } else {
    sortedKeys = allKeys.toList()..sort();
  }
  
  // 3. Build markdown table
  // Header row with formatted column names
  List<String> formattedHeaders = sortedKeys.map((key) => _formatHeaderKey(key)).toList();
  markdown.writeln('| ${formattedHeaders.join(' | ')} |');
  
  // Separator row
  markdown.writeln('| ${sortedKeys.map((_) => '---').join(' | ')} |');
  
  // Data rows (each SidebarCard becomes one row)
  for (var tableMap in tableMaps) {
    List<String> rowValues = sortedKeys.map((key) {
      var value = tableMap[key] ?? '';
      return value.toString().replaceAll('|', '\\|');  // Escape pipes
    }).toList();
    markdown.writeln('| ${rowValues.join(' | ')} |');
  }
  
  return markdown.toString();
}
```

**Example Use Case**:
Server sends 3 SidebarCards, each representing a course:
```json
[
  {"table": {"name": "CS101", "credits": "4", "semester": "Fall"}},
  {"table": {"name": "CS102", "credits": "4", "semester": "Spring"}},
  {"table": {"name": "MATH201", "credits": "3", "semester": "Fall"}}
]
```

Sidebar renders them as:
```
| Name     | Credits | Semester |
| -------- | ------- | -------- |
| CS101    | 4       | Fall     |
| CS102    | 4       | Spring   |
| MATH201  | 3       | Fall     |
```

### Header Key Formatting

```dart
String _formatHeaderKey(String key) {
  return key
      .split('_')
      .map((word) => word.isEmpty 
          ? '' 
          : word[0].toUpperCase() + word.substring(1).toLowerCase())
      .join(' ');
}

// Examples:
// "course_name" → "Course Name"
// "total_credits" → "Total Credits"
// "gpa" → "Gpa" (acceptable for acronyms)
```

This transforms snake_case API keys into user-friendly Title Case headers.

### Proxy Support for Images

```dart
String? imgUrl = card.imgUrl;
if (hasImage && proxyUrl != null && proxyUrl!.isNotEmpty) {
  imgUrl = proxyUrl! + "?url=" + card.imgUrl!;
}

Image.network(imgUrl!)
```

Same pattern as weblink preview—routes image requests through proxy to bypass CORS.

## Resizable Sidebar

### Implementation Details

**File**: `lib/screens/home_page.dart`

The sidebar width is **user-adjustable** via a drag handle, using a performance-optimized approach.

### ValueNotifier Optimization

```dart
final ValueNotifier<double> _sidebarWidthNotifier = ValueNotifier<double>(300.0);

// In build:
ValueListenableBuilder<double>(
  valueListenable: _sidebarWidthNotifier,
  builder: (context, sidebarWidth, child) {
    return LayoutBuilder(/* Use sidebarWidth here */);
  },
)
```

**Why ValueNotifier Instead of setState?**

**Problem with setState**:
```dart
onPanUpdate: (details) {
  setState(() {
    _sidebarWidth = (_sidebarWidth - details.delta.dx).clamp(200.0, 600.0);
  });
}
```
This calls `setState` **on every pixel of drag movement**, rebuilding the entire widget tree 60+ times per second. This causes:
- Visible lag during resize
- Dropped frames (janky animation)
- Potential ANR (Application Not Responding) on slower devices

**Solution with ValueNotifier**:
```dart
onPanUpdate: (details) {
  _sidebarWidthNotifier.value = 
      (_sidebarWidthNotifier.value - details.delta.dx).clamp(200.0, 600.0);
}
```
Only the `ValueListenableBuilder` rebuilds—a tiny subtree. The rest of the app (navbar, chat, message list) stays untouched.

**Performance Impact**: ~10x faster rebuilds, 60fps smooth resizing.

### Drag Handle UI

```dart
MouseRegion(
  cursor: SystemMouseCursors.resizeColumn,  // ↔ cursor
  child: GestureDetector(
    onPanUpdate: (details) {
      final newWidth = (_sidebarWidthNotifier.value - details.delta.dx)
          .clamp(200.0, 600.0);
      _sidebarWidthNotifier.value = newWidth;
    },
    onPanEnd: (details) {
      StorageService.saveSidebarWidth(_sidebarWidthNotifier.value);
    },
    child: Container(
      width: 8,  // Invisible hit area (easier to grab)
      child: Center(
        child: Container(
          width: 2,  // Visible divider line
          color: Colors.grey,
        ),
      ),
    ),
  ),
)
```

**UX Details**:
- **8px hit area**: Easier to target with mouse (mobile touch wouldn't use this)
- **2px visual divider**: Clear separation between chat and sidebar
- **Cursor change**: Immediate feedback that area is draggable
- **Clamp limits**: 200px minimum (readable), 600px maximum (doesn't dominate screen)

### Persistence

Width is saved to SharedPreferences after drag ends:

```dart
onPanEnd: (details) {
  StorageService.saveSidebarWidth(_sidebarWidthNotifier.value);
}
```

And loaded on app init:

```dart
void _loadSidebarWidth() async {
  double width = await StorageService.loadSidebarWidth();
  _sidebarWidthNotifier.value = width;
}
```

Users' preferred sidebar width persists across sessions.

## State Management Patterns

### State Lifting

The app follows **unidirectional data flow**:

```
HomePage (root state)
  ↓ props ↓
Navbar, Chat, RightSidebar (stateless display)
  ↓ callbacks ↓
HomePage (state updates)
  ↓ props ↓
UI rebuilds
```

**Example**: Deleting a conversation
```dart
// In Navbar (receives callback):
onTap: () => onDeleteConversation(conversation)

// Callback lives in HomePage:
Future<void> _deleteConversation(Conversation conversation) async {
  await _conversationRepository.removeConversation(conversation);
  setState(() {
    _conversations = _conversationRepository.getAllConversations();
  });
}
```

### Avoiding setState During Build

The code includes this safety check:

```dart
@override
void setState(VoidCallback fn) {
  if (mounted && !_isDisposing) {
    super.setState(fn);
  }
}
```

**Why Needed?**
- Asynchronous operations (like fetching messages) may complete after widget disposal
- Calling setState on disposed widget throws exception
- `_isDisposing` flag prevents setState during disposal sequence

### Scaffold Key for Drawer Control

```dart
final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

// Later:
_scaffoldKey.currentState?.openEndDrawer();
```

This allows **programmatic drawer opening** (not just swipe gestures), used when:
- User clicks sidebar button in app bar
- Message with sidebar content arrives (auto-open sidebar)

## Accessibility Considerations

### Tooltips on All Interactive Elements

```dart
IconButton(
  tooltip: AppLocalizations.of(context)!.sendMessage,
  icon: Icon(Icons.send),
  onPressed: _sendMessage,
)
```

Every icon-only button has a localized tooltip for:
- Screen reader users
- Mouse-hover users who need clarification
- Mobile long-press hint text

### Semantic Markdown Rendering

Using `flutter_markdown` provides:
- Proper heading hierarchy (h1, h2, h3)
- Clickable links with keyboard navigation
- Selectable text (copy-paste support)
- Screen reader-friendly structure

### Color Contrast

```dart
// Dark mode message bubble
color: isDarkMode ? colors.messageBackgroundLightTheme : colors.messageBackgroundDarkTheme
```

Message bubbles adapt to theme to maintain WCAG AA contrast ratios.

### Focus Management

```dart
final FocusNode _focusNode = FocusNode();

@override
void initState() {
  super.initState();
  _focusNode.requestFocus();  // Auto-focus input on load
}
```

Chat input gets immediate focus so users can start typing without clicking.

## Troubleshooting

### Drawer Not Opening
**Symptom**: Sidebar button does nothing

**Check**:
```dart
print("showRightSidebar: $showRightSidebar");
print("hasSidebarContent: $hasSidebarContent");
print("_isSidebarVisible: $_isSidebarVisible");
```

Drawer requires:
- Content exists (`hasSidebarContent == true`)
- Not enough space for desktop sidebar (`showRightSidebar == false`)
- User wants it open (`_isSidebarVisible == true`)

### Messages Not Scrolling to Bottom
**Symptom**: New messages appear but list doesn't auto-scroll

**Cause**: Missing `scrollToMessage(0)` call

**Fix** in `_addMessage`:
```dart
setState(() {
  _messages.insert(0, receivedMessage);
});
_chatKey.currentState?.scrollToMessage(0);  // ← Essential
```

### Layout Overflow Errors
**Symptom**: Yellow/black warning stripes, "RenderFlex overflowed"

**Common Causes**:
1. Missing `Expanded` or `Flexible` in Row/Column
2. Text without `overflow: TextOverflow.ellipsis`
3. Fixed-size widget in flex container

**Debug**:
```dart
// Wrap problematic widget:
LayoutBuilder(
  builder: (context, constraints) {
    print("Available width: ${constraints.maxWidth}");
    return ProblematicWidget();
  },
)
```

### Sidebar Width Not Persisting
**Symptom**: Sidebar resets to default width on reload

**Check**:
1. Is `onPanEnd` calling `saveSidebarWidth`?
2. Is `_loadSidebarWidth()` called in `initState`?
3. Is SharedPreferences initialized before loading?

**Test**:
```dart
void _loadSidebarWidth() async {
  double width = await StorageService.loadSidebarWidth();
  print("Loaded sidebar width: $width");  // Should print saved value
  _sidebarWidthNotifier.value = width;
}
```

### Performance Issues During Resize
**Symptom**: Lag, dropped frames when dragging sidebar

**Likely Cause**: Using `setState` instead of `ValueNotifier`

**Verify**:
```dart
// Should be ValueNotifier:
final ValueNotifier<double> _sidebarWidthNotifier = ValueNotifier(300.0);

// NOT:
double _sidebarWidth = 300.0;
setState(() => _sidebarWidth = newWidth);  // ❌ Rebuilds entire tree
```

## Design System Reference

### Color Scheme

Defined in `lib/colors.dart`:

```dart
// Brand colors
final primary = Color(0xFFC50E1F);  // TU Berlin red
final primaryVariant = Color(0xFFEA1026);  // Lighter red

// Neutrals
final white = Colors.white;
final black = Colors.black;
final whiteVariant = Colors.white70;  // Semi-transparent for secondary text
final blackVariant = Colors.black54;

// Semantic colors
final green = Color.fromARGB(255, 130, 182, 127);  // Success/upvote

// Theme-specific backgrounds
final backgroundLightTheme = Color.fromARGB(255, 248, 248, 248);
final backgroundDarkTheme = Color.fromARGB(255, 26, 26, 26);

final messageBackgroundLightTheme = Color(0xFF333333);  // Dark bubble in light theme
final messageBackgroundDarkTheme = Color(0xFFECECEC);  // Light bubble in dark theme
```

### Spacing Guidelines

- **Padding**: 8px increments (8, 16, 24, 32)
- **Margins**: 6px for tight spacing, 10px for standard
- **Icon sizes**: 16px (small), 20px (medium), 30px (large)
- **Border radius**: 12px (chips/badges), 16px (message bubbles), 30px (input field)

### Typography

Uses Material Design defaults with overrides:
- **Message text**: 18pt (readable on desktop)
- **Timestamps**: 12pt (secondary info)
- **Pinned messages**: 12pt (compact list)
- **Button text**: 16pt (clear CTAs)
