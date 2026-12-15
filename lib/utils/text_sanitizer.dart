class TextSanitizer {
  // private constructor
  TextSanitizer._();

  /// convert usual HTML tags to markdown
  static String ensureMarkdown(String text) {
    String result = text;

    // <b>, <strong> -> **text**
    result = result.replaceAllMapped(
      RegExp(r'<(b|strong)>(.*?)</(b|strong)>', caseSensitive: false, dotAll: true),
      (match) => '**${match.group(2)}**',
    );

    // <i>, <em> -> *text*
    result = result.replaceAllMapped(
      RegExp(r'<(i|em)>(.*?)</(i|em)>', caseSensitive: false, dotAll: true),
      (match) => '*${match.group(2)}*',
    );

    // <code> -> `text`
    result = result.replaceAllMapped(
      RegExp(r'<code>(.*?)</code>', caseSensitive: false, dotAll: true),
      (match) => '`${match.group(1)}`',
    );

    // <a href="url">text</a> -> [text](url)
    result = result.replaceAllMapped(
      RegExp(r'<a[^>]*href=["' + "'" + r']([^"' + "'" + r']+)["' + "'" + r'][^>]*>(.*?)</a>', caseSensitive: false, dotAll: true),
      (match) => '[${match.group(2)}](${match.group(1)})',
    );

    // <br>, <br/> -> double space + Newline
    result = result.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '  \n');

    // <p>text</p> -> text with Newlines
    result = result.replaceAllMapped(
      RegExp(r'<p>(.*?)</p>', caseSensitive: false, dotAll: true),
      (match) => '\n${match.group(1)}\n',
    );

    return result.trim();
  }
}