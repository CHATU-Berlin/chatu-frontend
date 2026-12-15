import 'dart:math';

import 'package:flutter/material.dart';
import 'package:chatu/l10n/app_localizations.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/message.dart';
import '../models/sidebar_card.dart';
import '../colors.dart' as colors;
import '../textsize.dart' as sizes;
import '../utils/text_sanitizer.dart';
import '../config/animation_config.dart';
import 'sidebar_card_animated.dart';
import 'sidebar_hover_card.dart';
import 'sidebar_table_helpers.dart';
import 'table_modal.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SidebarScrollEvent — cross-widget scroll synchronization
// ─────────────────────────────────────────────────────────────────────────────

/// Emitted when a pill button is hovered, so the sidebar can scroll the
/// corresponding card into view.
class SidebarScrollEvent {
  final String messageId;
  final int cardIndex;
  SidebarScrollEvent(this.messageId, this.cardIndex);
}

// ─────────────────────────────────────────────────────────────────────────────
// RightSidebar — the main sidebar widget
// ─────────────────────────────────────────────────────────────────────────────

/// Displays contextual sidebar cards for the currently selected [Message].
///
/// Supports three content modes:
/// - **Card list** — individual cards with images, URLs, and/or descriptions
/// - **Full table** — a single scrollable markdown table
/// - **Empty state** — a placeholder when no sidebar content is available
class RightSidebar extends StatefulWidget {
  final Message? message;
  final String? proxyUrl;

  /// Global notifier used by pill buttons to request a scroll-to-card action.
  static final ValueNotifier<SidebarScrollEvent?> scrollNotifier =
      ValueNotifier<SidebarScrollEvent?>(null);

  const RightSidebar({
    super.key,
    required this.message,
    required this.proxyUrl,
  });

  @override
  State<RightSidebar> createState() => _RightSidebarState();
}

class _RightSidebarState extends State<RightSidebar> {
  final ScrollController _scrollController = ScrollController();
  List<GlobalKey> _cardKeys = [];

  /// Compiled once — used to strip markdown links from card descriptions.
  static final RegExp _markdownLinkPattern =
      RegExp(r'\[([^\]]+)\]\([^\)]+\)');

  // ── Per-build caches (set in [build], used by card builders) ────────────

  late BoxDecoration _cachedCardDecoration;
  late MarkdownStyleSheet _cachedCardStyleSheet;

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    RightSidebar.scrollNotifier.addListener(_onScrollRequested);
  }

  @override
  void didUpdateWidget(RightSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.message != oldWidget.message && _scrollController.hasClients) {
      _scrollController.animateTo(
        0.0,
        duration: AnimationConfig.sidebarScrollDuration,
        curve: AnimationConfig.sidebarScrollCurve,
      );
    }
  }

  @override
  void dispose() {
    RightSidebar.scrollNotifier.removeListener(_onScrollRequested);
    _scrollController.dispose();
    super.dispose();
  }

  // ── Scroll handling ────────────────────────────────────────────────────────

  void _onScrollRequested() {
    final event = RightSidebar.scrollNotifier.value;
    if (event == null) return;
    if (widget.message?.id != event.messageId) return;
    _scrollToCard(event.cardIndex);
  }

  String? _cardKeysMessageId;

  /// Regenerates [_cardKeys] only when the message or count changes.
  void _updateCardKeys(String? messageId, int count) {
    if (_cardKeysMessageId != messageId || _cardKeys.length != count) {
      _cardKeysMessageId = messageId;
      _cardKeys = List.generate(count, (_) => GlobalKey());
    }
  }

  void _scrollToCard(int index) {
    if (index < 0 || index >= _cardKeys.length) return;
    final ctx = _cardKeys[index].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 300),
        alignment: 0.0,
        curve: Curves.easeOut,
      );
    }
  }

  // ── Shared decoration helpers ──────────────────────────────────────────────

  /// Standard card decoration used by all card variants and the full table view.
  BoxDecoration _buildCardDecoration(BuildContext context) {
    return BoxDecoration(
      color: colors.of(context).sidebarCardBg,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: colors.of(context).sidebarCardBorderColor,
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: colors.of(context).sidebarCardShadow,
          blurRadius: 12,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  /// Standard markdown style for card description text.
  MarkdownStyleSheet _buildCardStyleSheet(BuildContext context) {
    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: Theme.of(context).textTheme.bodySmall?.copyWith(
            height: 1.55,
            color: colors.of(context).sidebarCardText,
          ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            width: 1.0,
            color: colors.of(context).sidebarCardBorderColor,
          ),
        ),
      ),
    );
  }

  // ── Build tree ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final message = widget.message;

    if (message == null) {
      return _buildEmptyState(context);
    }

    // Cache decorations once per build cycle — avoids re-creating identical
    // BoxDecoration / MarkdownStyleSheet objects for every card.
    _cachedCardDecoration = _buildCardDecoration(context);
    _cachedCardStyleSheet = _buildCardStyleSheet(context);

    // Determine whether the "Show Table" button should appear in the header.
    final showTableButton = message.sidebarCards?.any(
          (card) => card.table != null && card.table!.isNotEmpty,
        ) ??
        false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Pinned header area — never scrolls ──
        _buildHeader(context, message, showTableButton),

        // ── Scrollable content area ──
        Expanded(
          child: _buildScrollableContent(context, message),
        ),
      ],
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────

  /// Builds the non-scrolling header section with the sidebar title and
  /// optional "Show Table" button.
  Widget _buildHeader(
    BuildContext context,
    Message message,
    bool showTableButton,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colors.of(context).sidebarCardBackground,
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.sidebarHeader != null &&
                message.sidebarHeader!.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 14, 7, 14),
                decoration: _cachedCardDecoration,
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    MarkdownBody(
                      data: TextSanitizer.ensureMarkdown(
                          message.sidebarHeader!),
                      selectable: true,
                      styleSheet: MarkdownStyleSheet.fromTheme(
                              Theme.of(context))
                          .copyWith(
                        p: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                            ),
                        h1: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                        h2: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    if (showTableButton)
                      _buildShowTableButton(context, message),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The "Show Table" pill-button inside the sidebar header.
  Widget _buildShowTableButton(BuildContext context, Message message) {
    return Material(
      color: colors.sidebarTableButtonMaterialColor,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          final String markdownTable;
          if (SidebarTableHelpers.isFullTableMessage(message)) {
            markdownTable =
                SidebarTableHelpers.extractFullTableMarkdown(message);
          } else {
            markdownTable = SidebarTableHelpers.convertAllTablesToMarkdown(
              message.sidebarCards!,
              message.sidebarColumnOrder,
            );
          }
          TableModal.show(context, markdownTable);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            gradient: colors.sidebarTableButtonGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: colors.sidebarTableButtonShadow,
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.table_chart_rounded,
                  size: 15, color: colors.sidebarTableButtonTextColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  AppLocalizations.of(context)!.showTable,
                  style: TextStyle(
                    color: colors.sidebarTableButtonTextColor,
                    fontSize: sizes.button,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Scrollable content ─────────────────────────────────────────────────────

  /// Builds either a full table view or a card list depending on the message.
  Widget _buildScrollableContent(BuildContext context, Message message) {
    if (message.sidebarCards == null || message.sidebarCards!.isEmpty) {
      return _buildEmptyState(context);
    }

    // Full table rendering for table-type messages
    if (SidebarTableHelpers.isFullTableMessage(message)) {
      return _buildFullTableView(context, message);
    }

    final cardsCount = message.sidebarCards!.length;
    _updateCardKeys(message.id, cardsCount);

    // Lazy card-by-card rendering — only visible cards are built.
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      itemCount: cardsCount,
      itemBuilder: (context, index) {
        final card = message.sidebarCards![index];
        return Container(
          key: _cardKeys[index],
          child: SidebarCardAnimated(
            key: ValueKey('${message.id}_$index'),
            index: index,
            child: _buildSidebarCard(context, card),
          ),
        );
      },
    );
  }

  // ── Full table view ────────────────────────────────────────────────────────

  /// Renders a full markdown table with bidirectional scrolling.
  Widget _buildFullTableView(BuildContext context, Message message) {
    final fullMarkdown =
        SidebarTableHelpers.extractFullTableMarkdown(message);
    final estimatedColCount =
        SidebarTableHelpers.estimateColumnCount(fullMarkdown);
    final double minTableWidth = max(500.0, estimatedColCount * 150.0);

    _updateCardKeys(message.id, 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double availableWidth = constraints.maxWidth - 24;
        final double tableWidth = max(availableWidth, minTableWidth);

        return SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Container(
            key: _cardKeys[0],
            child: SidebarCardAnimated(
              key: ValueKey('${message.id}_table'),
              index: 0,
              child: SidebarHoverCard(
                child: Container(
                  decoration: _cachedCardDecoration,
                  clipBehavior: Clip.antiAlias,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.all(14),
                    child: SizedBox(
                      width: tableWidth,
                      child: MarkdownBody(
                        data: fullMarkdown,
                        selectable: true,
                        styleSheet: MarkdownStyleSheet.fromTheme(
                                Theme.of(context))
                            .copyWith(
                          p: TextStyle(fontSize: sizes.tableContent),
                          horizontalRuleDecoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                width: 1.0,
                                color: Theme.of(context).dividerColor,
                              ),
                            ),
                          ),
                        ),
                        onTapLink: (text, href, title) async {
                          if (href != null) {
                            final hrefUri = Uri.parse(href);
                            if (await canLaunchUrl(hrefUri)) {
                              await launchUrl(hrefUri);
                            }
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────

  /// Placeholder shown when no sidebar content is available.
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.of(context).sidebarEmptyBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.info_outline_rounded,
              size: 36,
              color: colors.of(context).sidebarEmptyText,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.sidebarPlaceholder,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.of(context).sidebarEmptyText,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }

  // ── Card builders ──────────────────────────────────────────────────────────

  /// Dispatches to the correct card variant based on the card's content.
  ///
  /// Three visual variants:
  /// - **Image card** — hero image with optional description & URL chip
  /// - **URL card** — description + clickable URL chip (no image)
  /// - **Description-only card** — plain markdown text
  Widget _buildSidebarCard(BuildContext context, SidebarCard card) {
    final hasImage = card.imgUrl != null && card.imgUrl!.isNotEmpty;
    final hasUrl = card.url != null && card.url!.isNotEmpty;
    final hasDescription =
        card.cardDescription != null && card.cardDescription!.isNotEmpty;

    if (hasImage) {
      return _buildImageCard(context, card, hasUrl, hasDescription);
    }
    if (hasUrl) {
      return _buildUrlCard(context, card, hasDescription);
    }
    if (hasDescription) {
      return _buildDescriptionOnlyCard(context, card);
    }
    return const SizedBox.shrink();
  }

  /// Image card — hero image with optional description & URL chip.
  Widget _buildImageCard(
    BuildContext context,
    SidebarCard card,
    bool hasUrl,
    bool hasDescription,
  ) {
    // Resolve the image URL through the proxy if configured.
    String resolvedImageUrl = card.imgUrl!;
    if (widget.proxyUrl != null && widget.proxyUrl!.isNotEmpty) {
      resolvedImageUrl = '${widget.proxyUrl!}?url=${card.imgUrl!}';
    }

    final descriptionWidget = hasDescription
        ? _buildDescriptionMarkdown(context, card.cardDescription!)
        : null;

    return Padding(
      padding: sizes.borderRadiusImageCard,
      child: SidebarHoverCard(
        child: Container(
          decoration: _cachedCardDecoration,
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.vertical(
                    top: sizes.borderRadiusTable.topLeft),
                child: Image.network(
                  resolvedImageUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 100,
                    color: colors.of(context).sidebarImagePlaceholderBg,
                    child: Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color:
                            colors.of(context).sidebarImagePlaceholderIcon,
                      ),
                    ),
                  ),
                ),
              ),
              if (descriptionWidget != null || hasUrl)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (descriptionWidget != null) descriptionWidget,
                      if (hasUrl) ...[
                        const SizedBox(height: 8),
                        _buildUrlChip(context, card.url!),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// URL card — description + clickable URL chip (no image).
  Widget _buildUrlCard(
    BuildContext context,
    SidebarCard card,
    bool hasDescription,
  ) {
    final descriptionWidget = hasDescription
        ? _buildDescriptionMarkdown(context, card.cardDescription!)
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SidebarHoverCard(
        child: Container(
          decoration: _cachedCardDecoration,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (descriptionWidget != null) descriptionWidget,
                const SizedBox(height: 8),
                _buildUrlChip(context, card.url!),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Description-only card — plain markdown text.
  Widget _buildDescriptionOnlyCard(BuildContext context, SidebarCard card) {
    final cleanDescription = _stripMarkdownLinks(card.cardDescription!);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SidebarHoverCard(
        child: Container(
          decoration: _cachedCardDecoration,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: MarkdownBody(
              data: cleanDescription,
              selectable: true,
              styleSheet: _cachedCardStyleSheet,
            ),
          ),
        ),
      ),
    );
  }

  // ── Shared card sub-widgets ────────────────────────────────────────────────

  /// Markdown body for a card description, with links stripped to plain text.
  Widget _buildDescriptionMarkdown(
    BuildContext context,
    String rawDescription,
  ) {
    final cleanText = _stripMarkdownLinks(rawDescription);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: MarkdownBody(
        data: cleanText,
        selectable: true,
        styleSheet: _cachedCardStyleSheet,
      ),
    );
  }

  /// Clickable URL chip that opens the link in an external browser.
  Widget _buildUrlChip(BuildContext context, String url) {
    final displayUrl = Uri.tryParse(url)?.host ?? url;
    return Material(
      color: colors.of(context).sidebarUrlChipBackground,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _launchUrl(url),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.open_in_new_rounded,
                size: 13,
                color: colors.sidebarUrlChipTextColor,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  displayUrl,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.sidebarUrlChipTextColor,
                    fontSize: sizes.button,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Utility ────────────────────────────────────────────────────────────────

  /// Strips markdown link syntax, keeping only the display text.
  String _stripMarkdownLinks(String text) {
    return text.replaceAllMapped(
      _markdownLinkPattern,
      (match) => match.group(1) ?? '',
    );
  }

  /// Opens [url] in an external browser.
  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Could not launch $url');
    }
  }
}