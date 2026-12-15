import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:html/parser.dart' as html;
import 'package:html/dom.dart';
import 'button.dart';
import 'sidebar_card.dart';

part 'message.g.dart';

@HiveType(typeId: 1)
class Message extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String owner;

  @HiveField(2)
  final DateTime timestamp;

  @HiveField(3)
  final String content;

  @HiveField(4)
  final String type; // 'text', 'table', 'weblink', 'html'

  @HiveField(5)
  String pinTitle;

  @HiveField(6)
  int rating;

  @HiveField(7)
  final String? sidebarHeader;

  @HiveField(8)
  final List<SidebarCard>? sidebarCards;

  @HiveField(9)
  final List<String>? sidebarColumnOrder;

  @HiveField(10)
  final List<Button>? buttons;

  @HiveField(11)
  int? selectedButtonIndex;

  Message({
    required this.id,
    required this.owner,
    required this.content,
    required this.type,
    this.pinTitle = '',
    this.rating = 0,
    List<Button>? buttons,
    DateTime? timestamp,
    this.sidebarHeader,
    this.sidebarCards,
    this.sidebarColumnOrder,
    this.selectedButtonIndex,
  }) :
    timestamp = timestamp ?? DateTime.now(),
    buttons = buttons != null
      ? List.generate(
          buttons.length,
          (i) => Button(
            index: i,
            title: buttons[i].title,
            payload: buttons[i].payload,
          ),
        ) 
      : null;

  bool get isMine => owner == 'myself';

  bool get isPinned => pinTitle.isNotEmpty;

  void togglePin() {
    isPinned ? unpin() : pin();
  }

  void pin() {
    if (pinTitle.isEmpty) {
      pinTitle = content.trim();
      if (pinTitle.length > 80) {
        pinTitle = pinTitle.substring(0, 80);
      }
    }
  }

  void unpin() {
    pinTitle = '';
  }

  void upvote() {
    rating = 1;
  }

  void downvote() {
    rating = -1;
  }

  void resetRating() {
    rating = 0;
  }

  factory Message.fromJson(String messageId, Map<String, dynamic> contentJson, Map<String, dynamic>? sidebarJson, String owner) {
    if (!contentJson.containsKey('text')) {
      throw const FormatException('Failed to load message.');
    }

    String content = contentJson['text'];
    String type = 'text';

    if (isWebsitePreviewMessage(content)) {
      type = 'websitepreview';

    // check if message contains a table
    } else if (isTableMessage(content)) {
      content = convertTable(content);
      type = 'table';

    // check if message contains HTML content
    } else if (isHtmlContentMessage(content)) {
      content = extractHtml(content);
      type = 'html';

    } else if (isWeblinkMessage(content)) {
      type = 'weblink';
    }

    // parse buttons
    List<Button>? buttons;
    if (contentJson.containsKey('buttons')) {
      buttons = (contentJson['buttons'] as List)
          .where((btn) {
            final title = btn['title'];
            return title != null && title.toString().trim().isNotEmpty;
          })
          .map((btn) => Button.fromJson(btn))
          .toList();
    }

    // detect sidebar info, default to null
    String? sidebarHeader = sidebarJson?['header'];
    List<SidebarCard>? sidebarCards;
    List<String>? sidebarColumnOrder;

    // parse column order if provided
    if (sidebarJson != null && sidebarJson.containsKey('column_order') && sidebarJson['column_order'] is List) {
      sidebarColumnOrder = (sidebarJson['column_order'] as List)
          .map((e) => e.toString())
          .toList();
    }

    // parse sidebar cards list
    if (sidebarJson != null && sidebarJson.containsKey('content') && sidebarJson['content'] is List) {
      final contentList = sidebarJson['content'] as List<dynamic>;
      sidebarCards = contentList
          .whereType<Map<String, dynamic>>()
          .map((e) => SidebarCard.fromJson(e))
          .toList();
    }

    // For table-type messages: bridge the table content into sidebar fields
    // so it renders in the right sidebar instead of inline in the chat bubble.
    String? resolvedSidebarHeader = sidebarHeader;
    List<SidebarCard>? resolvedSidebarCards = sidebarCards;
    String chatContent = content;

    if (type == 'table') {
      // Extract title from markdown (### Title line) if present
      final titleMatch = RegExp(r'^###\s+(.+)$', multiLine: true).firstMatch(content);
      final tableTitle = titleMatch?.group(1)?.trim();

      // Set sidebar header from the table title or a generic label
      resolvedSidebarHeader = resolvedSidebarHeader ?? tableTitle ?? 'Table';

      // Store reference to the full markdown table content for sidebar rendering
      // We use a special SidebarCard with the full markdown in cardDescription
      // and a marker in the table field so the sidebar knows it's a table
      if (resolvedSidebarCards == null || resolvedSidebarCards.isEmpty) {
        resolvedSidebarCards = [
          SidebarCard(
            cardDescription: content, // Full markdown table for sidebar
            table: {'__full_table_markdown__': content}, // Marker for table rendering
          ),
        ];
      }

      // Clean up the chat content — show just the title, the table will be in sidebar
      chatContent = tableTitle ?? 'Table';
    }

    Message message = Message(
      id: messageId,
      owner: owner,
      content: chatContent,
      type: type,
      rating: 0,
      buttons: buttons,
      sidebarHeader: resolvedSidebarHeader,
      sidebarCards: resolvedSidebarCards,
      sidebarColumnOrder: sidebarColumnOrder,
      selectedButtonIndex: null, // by default not selected
    );

    return message;
  }

  static bool isWeblinkMessage(String text) {
    return containsKeyword(text, "http", "http", threshold: 250);
  }

  static bool isWebsitePreviewMessage(String text) {
    String wordDe = 'Vorschau:';
    String wordEn = 'Preview:';
    return containsKeyword(text, wordDe, wordEn, threshold: 250);
  }

  static bool isTableMessage(String text) {
    String wordA = 'frame--type-table';
    String wordB = '<table border="1" class="dataframe">';
    return containsKeyword(text, wordA, wordB, threshold: 1500);
  }

  static bool isHtmlContentMessage(String text) {
    String wordDe = 'Vorschau:  \n <div';
    String wordEn = 'Preview:  \n <div';
    return containsKeyword(text, wordDe, wordEn, threshold: 250);
  }

  static bool containsKeyword(String text, String wordA, String wordB, {bool mustContainBoth = false, int threshold = -1}) {
    // trim text is necessary
    String relevantText = text;
    if (threshold > 0) {
      relevantText = text.substring(0, text.length < threshold ? text.length : threshold);
    }
    
    int indexA = relevantText.indexOf(wordA);
    int indexB = relevantText.indexOf(wordB);

    if (mustContainBoth) {
      return (indexA != -1 && indexB != -1); // return true if both indicator words are found
    } else {
      return (indexA + indexB) != -2; // return true if one of the indicator words is found
    }
  }

  static String extractUrl(String text) {
    RegExp regex = RegExp(r'\((https?://[^\)]+)\)');
    Match? match = regex.firstMatch(text);

    if (match != null) {
      return match.group(1) ?? text;
    }
    throw const FormatException('Failed to parse URL.');
  }

  static String? extractTitle(String text) {
    Document document = html.parse(text);
    Element? headerElement = document.querySelector('h1, h2, h3');

    return headerElement?.text.trim();
  }

  static String? extractTableHtml(String text) {
    RegExp regex = RegExp(r'<table.*?>.*?<\/table>', dotAll: true);
    Match? match = regex.firstMatch(text);

    return match?.group(0);
  }

  static String convertTable(String input) {
    String markdownCode = '';

    // Extract title if present
    String? title = extractTitle(input);
    if (title != null) {
      markdownCode += '### $title\n\n';
    }

    // Extract table
    String? tableHtml = extractTableHtml(input);
    if (tableHtml == null) {
      return markdownCode; // Return only the title if there's no table
    }

    // Parse HTML table
    Document document = html.parse(tableHtml);
    Element? tableElement = document.querySelector('table');

    if (tableElement != null) {
      List<Element> rows = tableElement.getElementsByTagName('tr');
      
      List<List<String>> tableData = [];

      for (var row in rows) {
        // Extract headers from <th> OR data from <td>
        List<Element> headers = row.getElementsByTagName('th');
        List<Element> cells = row.getElementsByTagName('td');

        List<String> rowData = [];
        
        for (var cell in headers.isNotEmpty ? headers : cells) {
          rowData.add(extractCellText(cell));
        }

        if (rowData.isNotEmpty) {
          tableData.add(rowData);
        }
      }

      // Convert extracted tableData into markdown format
      if (tableData.isNotEmpty) {
        // Extract headers (first row)
        List<String> headers = tableData.first;
        markdownCode += "| ${headers.join(" | ")} |\n";
        markdownCode += "| ${headers.map((_) => "---").join(" | ")} |\n";

        // Generate table rows (excluding first row, since it's a header)
        for (var row in tableData.skip(1)) {
          markdownCode += "| ${row.join(" | ")} |\n";
        }
      }
    }

    return markdownCode;
  }

  static String extractCellText(Element cell) {
    // if the cell contains a link, format it as markdown as well
    Element? link = cell.querySelector('a');
    if (link != null) {
      String linkText = link.text.trim();
      String? href = link.attributes['href'];
      return href != null ? "[$linkText]($href)" : linkText;
    }

    // otherwise, return normal cell text
    return cell.text.trim();
  }

  static String extractHtml(String text) {
    RegExp regex = RegExp(r'(<div.*?>.*<\/div>)', dotAll: true);
    Match? match = regex.firstMatch(text);

    if (match != null) {
      return match.group(1) ?? text;
    }
    throw const FormatException('Failed to parse HTML.');
  }

}
