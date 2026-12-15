import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:chatu/l10n/app_localizations.dart';
import '../config/deployment.dart';

class PrivacyModal {
  static void showPrivacyModal(BuildContext context, Function setPrivacyModalSeen) {
    final notice = privacyUrl;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.privacyPolicy, style: TextStyle(fontWeight: FontWeight.bold)),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 640,
              maxHeight: MediaQuery.of(context).size.height * 0.5,
            ),
            child: SingleChildScrollView(
              child: MarkdownBody(
                data: notice == null
                    ? AppLocalizations.of(context)!.privacyPolicyContent
                    : '[${AppLocalizations.of(context)!.privacyPolicy}]($notice)',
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
                setPrivacyModalSeen();
              },
              child: Text(AppLocalizations.of(context)!.accept),
            ),
          ],
        );
      },
    );
  }
}
