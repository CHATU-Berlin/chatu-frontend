import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:chatu/l10n/app_localizations.dart';
import 'dart:math';
import '../colors.dart' as colors;
import '../textsize.dart' as sizes;
import 'sidebar_table_helpers.dart';

class TableModal {
  static void show(BuildContext context, String markdownTable, {int? colCount}) {
    int estimatedColCount = colCount ?? SidebarTableHelpers.estimateColumnCount(markdownTable);
    double minTableWidth = max(500, estimatedColCount * 120);

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: colors.of(context).tableBackground,
          shape: RoundedRectangleBorder(
            borderRadius: sizes.borderRadiusTable,
            side: BorderSide(
              color: colors.of(context).tableBorder,
              width: 1,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              double margin = constraints.maxWidth > 800 ? 100 : 0;
              double maxWidth = constraints.maxWidth - margin;
              return Container(
                padding: sizes.tablePadding,
                width: maxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context)!.tableDetailView,
                            style: TextStyle(
                              fontSize: sizes.tableHeader,  
                              fontWeight: FontWeight.bold,
                              color: colors.of(context).tableText,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          color: colors.of(context).tableText,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),

                    // Table content with horizontal & vertical scroll
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: max(maxWidth - 34, minTableWidth),
                            ),
                            child: MarkdownBody(
                              data: markdownTable,
                              styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                                p: TextStyle(
                                  fontSize: sizes.tableContent,
                                  color: colors.of(context).tableText,
                                ),
                                strong: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: colors.of(context).tableText,
                                ),
                                tableBorder: TableBorder(
                                  horizontalInside: BorderSide(
                                    color: colors.of(context).tableBorder,
                                    width: 1.0,
                                  ),
                                ),
                                tableCellsPadding: sizes.tableCellPadding,
                                horizontalRuleDecoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                      width: 1.0,
                                      color: colors.of(context).tableBorder,
                                    ),
                                  ),
                                ),
                              ),
                              onTapLink: (text, href, title) async {
                                if (href != null) {
                                  Uri hrefUri = Uri.parse(href);
                                  if (await canLaunchUrl(hrefUri)) {
                                    await launchUrl(hrefUri);
                                    return;
                                  }
                                }
                                throw 'could not launch $href';
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}