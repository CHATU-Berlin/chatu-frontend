import '../models/message.dart';
import '../models/sidebar_card.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SidebarTableHelpers — pure data-transformation utilities for sidebar tables
// ─────────────────────────────────────────────────────────────────────────────

/// Static helpers that convert [SidebarCard] table data into markdown and
/// detect table-type messages.
///
/// All methods are pure functions with no Flutter/widget dependencies so they
/// can be unit-tested and reused (e.g. by [TableModal]).
class SidebarTableHelpers {
  SidebarTableHelpers._(); // prevent instantiation

  // ── Detection ──────────────────────────────────────────────────────────────

  /// Returns `true` when [message] carries a full markdown table that should
  /// be rendered as a scrollable table view rather than individual cards.
  static bool isFullTableMessage(Message message) {
    final cards = message.sidebarCards;
    return message.type == 'table' ||
        (cards != null &&
            cards.length == 1 &&
            cards.first.table != null &&
            cards.first.table!.containsKey('__full_table_markdown__'));
  }

  // ── Extraction ─────────────────────────────────────────────────────────────

  /// Extracts the raw markdown table string from a bridged table [message].
  ///
  /// Falls back to [SidebarCard.cardDescription] and ultimately to
  /// [Message.content] if the special `__full_table_markdown__` key is absent.
  static String extractFullTableMarkdown(Message message) {
    final cards = message.sidebarCards;
    if (cards != null && cards.isNotEmpty) {
      final firstCard = cards.first;
      final table = firstCard.table;
      if (table != null && table.containsKey('__full_table_markdown__')) {
        return table['__full_table_markdown__'].toString();
      }
      if (firstCard.cardDescription != null) {
        return firstCard.cardDescription!;
      }
    }
    return message.content;
  }

  /// Estimates the number of columns by inspecting the first pipe-delimited
  /// row of [markdownTable].
  ///
  /// Returns `4` as a safe fallback when no pipes are found.
  static int estimateColumnCount(String markdownTable) {
    final rows = markdownTable.trim().split('\n');
    for (final row in rows) {
      if (row.contains('|')) {
        return row.split('|').where((col) => col.trim().isNotEmpty).length;
      }
    }
    return 4;
  }

  // ── Conversion ─────────────────────────────────────────────────────────────

  /// Merges the table data of all [cards] into a single markdown table string.
  ///
  /// When [columnOrder] is provided its keys appear first (in that order);
  /// remaining keys are appended alphabetically.
  static String convertAllTablesToMarkdown(
    List<SidebarCard> cards,
    List<String>? columnOrder,
  ) {
    final tableMaps = cards
        .where((card) => card.table != null && card.table!.isNotEmpty)
        .map((card) => card.table!)
        .toList();

    if (tableMaps.isEmpty) return '';

    // Collect every column key across all cards.
    final Set<String> allKeys = {};
    for (final tableMap in tableMaps) {
      allKeys.addAll(tableMap.keys);
    }

    // Determine column order: explicit order first, then alphabetical remainder.
    final List<String> sortedKeys;
    if (columnOrder != null && columnOrder.isNotEmpty) {
      sortedKeys = columnOrder.where((key) => allKeys.contains(key)).toList();
      final remainingKeys = allKeys
          .where((key) => !sortedKeys.contains(key))
          .toList()
        ..sort();
      sortedKeys.addAll(remainingKeys);
    } else {
      sortedKeys = allKeys.toList()..sort();
    }

    final buffer = StringBuffer();

    // Header row
    final headers = sortedKeys.map(formatHeaderKey).toList();
    buffer.writeln('| ${headers.join(' | ')} |');

    // Separator row
    buffer.writeln('| ${sortedKeys.map((_) => '---').join(' | ')} |');

    // Data rows — each SidebarCard becomes one row.
    for (final tableMap in tableMaps) {
      final values = sortedKeys.map((key) {
        final value = tableMap[key] ?? '';
        return value.toString().replaceAll('|', '\\|').replaceAll('\n', ' ');
      }).toList();
      buffer.writeln('| ${values.join(' | ')} |');
    }

    return buffer.toString();
  }

  /// Converts a `snake_case` key into **Title Case** for table headers.
  static String formatHeaderKey(String key) {
    return key
        .split('_')
        .map((word) => word.isEmpty
            ? ''
            : word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }
}
