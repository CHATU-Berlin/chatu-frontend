import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:chatu/l10n/app_localizations.dart';
import '../config/deployment.dart';

class ImprintModal {
  static void showImprintModal(BuildContext context) {
    final notice = imprintUrl;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.balance),
              SizedBox(width: 10),
              Text(AppLocalizations.of(context)!.imprint),
            ],
          ),
          content: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 640,
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              child: MarkdownBody(
                data: notice == null
                    ? AppLocalizations.of(context)!.imprintContent
                    : '[${AppLocalizations.of(context)!.imprint}]($notice)',
                styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)),
                selectable: true,
                onTapLink: (text, href, title) async {
                  if (href != null && await canLaunch(href)) {
                    await launch(href, forceSafariVC: false, forceWebView: false);
                  } else {
                    throw 'Could not launch $href';
                  }
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(AppLocalizations.of(context)!.close),
            ),
          ],
        );
      },
    );
  }
}
