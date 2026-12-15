import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html;
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../textsize.dart' as sizes;
import '../colors.dart' as colors;

class WeblinkPreview extends StatefulWidget {
  final String content;
  final String? proxyUrl;
  final Color? linkColor;

  const WeblinkPreview({
    super.key,
    required this.content,
    required this.proxyUrl,
    this.linkColor,
  });
  @override
  State<WeblinkPreview> createState() => _WeblinkPreview();
}

class _WeblinkPreview extends State<WeblinkPreview> {
  /// Static cache so fetched website data survives widget recreation
  /// (e.g. when the parent list rebuilds after sending a new message).
  static final Map<String, Future<Map<String, String>>> _cache = {};

  late Future<Map<String, String>> _websiteData;
  late String _url;

  @override
  void initState() {
    super.initState();
    _url = _extractUrl(widget.content);
    var fetchUrl = _url;
    if (widget.proxyUrl != null && widget.proxyUrl!.isNotEmpty) {
      fetchUrl = widget.proxyUrl! + "?" + "url=" + _url;
    }
    _websiteData = _cache.putIfAbsent(fetchUrl, () => _fetchWebsiteData(fetchUrl));
  }

  String _extractUrl(String text) {
    RegExp regex = RegExp(r'\((https?://[^\)]+)\)');
    Match? match = regex.firstMatch(text);
    if (match != null) {
      return match.group(1) ?? text;
    }
    throw const FormatException('Failed to parse URL.');
  }

  Future<Map<String, String>> _fetchWebsiteData(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception('Failed to load website');
    }
    var document = html.parse(response.body);
    // Extract the title
    var title = document.head?.querySelector('title')?.text ?? '';
    // Extract the description
    var description = document.head
        ?.querySelector('meta[name="description"]')
        ?.attributes['content'] ?? '';
    // Extract the favicon URL
    var favicon = document.head
            ?.querySelector('link[rel="icon"]')
            ?.attributes['href'] ??
        '';
    return {
      'title': title,
      'description': description,
      'favicon': favicon,
    };
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, String>>(
      future: _websiteData,
      builder: (context, snapshot) {
        String title = 'TU Berlin';
        String description = '';
        String favicon = '';
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasData) {
          final data = snapshot.data!;
          title = data['title'] ?? '';
          description = data['description'] ?? '';
          favicon = data['favicon'] ?? '';
        }
        return Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.network(
                    favicon,
                    width: 48,
                    height: 48,
                    errorBuilder: (context, error, stackTrace) =>
                      Image.asset('assets/favicon.png',
                        width: 48,
                        height: 48,
                      ),
                  ),
                  SizedBox(width: 8.0),
                  Expanded(child: Text(title, style: TextStyle(fontSize: sizes.weblinkTitle, fontWeight: FontWeight.bold))),
                ],
              ),
              SizedBox(height: 4.0),
              if (description.isNotEmpty)
                Text(description, maxLines: 2, overflow: TextOverflow.ellipsis),
              SizedBox(height: 8.0),
              RichText(
                text: TextSpan(
                  text: _url,
                  style: TextStyle(fontSize: sizes.weblinkUrl, color: widget.linkColor ?? colors.linkColor, decoration: TextDecoration.underline),
                  recognizer: TapGestureRecognizer()..onTap = () {
                    launchUrl(Uri.parse(_url));
                  },
                ),
              ),
              SizedBox(height: 8.0),
              MarkdownBody(
                data: widget.content,
                styleSheet: MarkdownStyleSheet(
                  p: TextStyle(
                    fontSize: sizes.weblinkContent,
                    color: colors.of(context).whiteOrBlack,
                  ),
                  a: TextStyle(
                    color: widget.linkColor ?? colors.linkColor,
                    decoration: TextDecoration.underline,
                  ),
                ),
                onTapLink: (text, href, title) async {
                  if (href != null && await canLaunch(href)) {
                    await launch(href, forceSafariVC: false, forceWebView: false);
                  }
                },
              ),
              SizedBox(height: 4.0),
            ],
          ),
        );
      },
    );
  }
}
