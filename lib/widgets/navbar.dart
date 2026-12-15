import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:chatu/l10n/app_localizations.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../screens/settings_modal.dart';
import '../screens/imprint_modal.dart';
import '../colors.dart' as colors;
import '../textsize.dart' as sizes;

class Navbar extends StatelessWidget {
  final List<Conversation> conversations;
  final String currentTheme;
  final String currentLocale;
  final Function(String) setTheme;
  final Function(String) setLanguage;
  final Function deleteAllMessagesAndSettings;
  final VoidCallback? launchChaTUStatsURL;
  final VoidCallback onNewConversation;
  final Function(Conversation) onSelectConversation;
  final Function(Conversation) onDeleteConversation;
  final Function(Conversation, String) onRenameConversation;
  final Conversation? activeConversation;
  final Function(Message) onSelectPinnedMessage;
  final Function(Message) onUnpinMessage;
  final Function(Message, String) onRenamePinnedMessage;
  final bool widescreen;
  final bool isTyping;
  final VoidCallback? onShowOnboarding;
  final Key? settingsKey;

  const Navbar({
    super.key,
    required this.conversations,
    required this.currentTheme,
    required this.currentLocale,
    required this.setTheme,
    required this.setLanguage,
    required this.deleteAllMessagesAndSettings,
    required this.launchChaTUStatsURL,
    required this.onNewConversation,
    required this.onSelectConversation,
    required this.onDeleteConversation,
    required this.onRenameConversation,
    required this.activeConversation,
    required this.onSelectPinnedMessage,
    required this.onUnpinMessage,
    required this.onRenamePinnedMessage,
    required this.widescreen,
    this.isTyping = false,
    this.onShowOnboarding,
    this.settingsKey,
  });

  Future<void> _showRenameDialog(BuildContext context, Conversation conversation) async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return _RenameDialog(
          title: AppLocalizations.of(context)!.rename,
          initialValue: conversation.name,
          hintText: AppLocalizations.of(context)!.newName,
          onConfirm: (newName) {
            onRenameConversation(conversation, newName);
          },
        );
      },
    );
  }

  Future<void> _showRenamePinDialog(BuildContext context, Message message) async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return _RenameDialog(
          title: AppLocalizations.of(context)!.rename,
          initialValue: message.pinTitle,
          hintText: AppLocalizations.of(context)!.newName,
          onConfirm: (newName) {
            if (onRenamePinnedMessage != null) {
              onRenamePinnedMessage!(message, newName);
            }
          },
        );
      },
    );
  }

  Widget _buildPinnedMessage(BuildContext context, Message message) {
    return Container(
      margin: EdgeInsets.only(left: 32, right: 0, bottom: 2),
      child: ListTile(
        dense: true,
        contentPadding: EdgeInsets.only(left: 16, right: 0),
        leading: Icon(
          Icons.bookmark,
          size: 20,
        ),
        title: Text(
          message.pinTitle,
          style: TextStyle(
            fontSize: sizes.pinnedMessageTitle,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        onTap: () {
          onSelectPinnedMessage(message);
        },
        trailing: PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            size: 16,
          ),
          onSelected: (value) {
            if (value == 'unpin') {
              message.togglePin();
              if (onUnpinMessage != null) {
                onUnpinMessage!(message);
              }
            } else if (value == 'rename') {
              _showRenamePinDialog(context, message);
            }
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem(
              value: 'rename',
              child: ListTile(
                dense: true,
                leading: Icon(Icons.edit, size: 20),
                title: Text(
                  AppLocalizations.of(context)!.rename,
                  style: TextStyle(fontSize: sizes.popupMenuItem),
                ),
              ),
            ),
            PopupMenuItem(
              value: 'unpin',
              child: ListTile(
                dense: true,
                leading: Icon(Icons.delete, size: 20, color: Colors.red),
                title: Text(
                  AppLocalizations.of(context)!.delete,
                  style: TextStyle(fontSize: sizes.popupMenuItem),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final navBgColor = Theme.of(context).drawerTheme.backgroundColor ?? colors.of(context).background;

    return Drawer(
      child: Column(
        children: <Widget>[
          // Header & New Conversation Button (Opaque to prevent messages from showing through)
          Material(
            color: navBgColor,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.only(top: widescreen ? 0 : 32, bottom: 16),
                  child: Center(
                    child: isTyping
                        ? Image.asset('assets/chatu_animated.gif', width: 240, height: 240)
                        : Image.asset('assets/logo.png', width: 240, height: 240),
                  ),
                ),
                // Start New Conversation Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onNewConversation,
                      icon: Icon(Icons.add_comment, color: colors.primary),
                      label: Text(
                        AppLocalizations.of(context)!.newConversation,
                        style: TextStyle(color: colors.of(context).primaryOrPrimaryVariant),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: colors.of(context).newConversationButtonBg,
                        side: BorderSide(color: colors.primary, width: 1),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        textStyle: TextStyle(fontSize: sizes.pillButtonText),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          // Conversations List
          Expanded(
            child: ClipRect(
              clipBehavior: Clip.hardEdge,
              child: ListView.builder(
                padding: EdgeInsets.zero,
                clipBehavior: Clip.hardEdge,
                itemCount: conversations.length,
                itemBuilder: (context, i) {
                  bool isSelected = activeConversation?.id == conversations[i].id;
                  final conversation = conversations[i];
                  final pinnedMessages = conversation.messages.where((msg) => msg.isPinned).toList();
                  final count = pinnedMessages.length;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Conversation ListTile
                      ListTile(
                        leading: Icon(Icons.forum, color: isSelected ? colors.white : null),
                        contentPadding: const EdgeInsets.only(left: 16, right: 0),
                        title: Text(
                          conversation.name.isNotEmpty
                            ? conversation.name
                            : DateFormat.yMMMd(Localizations.localeOf(context).languageCode).add_jm().format(conversation.started),
                          style: TextStyle(color: isSelected ? colors.white : null),
                        ),
                        tileColor: isSelected ? colors.primary : null,
                        onTap: () {
                          onSelectConversation(conversation);
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (pinnedMessages.isNotEmpty)
                              Tooltip(
                                message: AppLocalizations.of(context)!.pinnedMessages(pinnedMessages.length),
                                child:
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isSelected ? colors.primaryVariant : colors.of(context).messageBackground,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    constraints: const BoxConstraints(minHeight: 18),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.bookmark, size: 16, color: isSelected ? colors.white : null),
                                        const SizedBox(width: 4),
                                        Text(
                                          count > 99 ? '99+' : count.toString(),
                                          style: TextStyle(
                                            color: isSelected ? colors.white : null,
                                            fontSize: sizes.pinnedBadge,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                              ),
                            PopupMenuButton<String>(
                              icon: Icon(Icons.more_vert, color: isSelected ? colors.white : null),
                              onSelected: (value) {
                                if (value == 'rename') {
                                  _showRenameDialog(context, conversation);
                                } else if (value == 'delete') {
                                  onDeleteConversation(conversation);
                                }
                              },
                              itemBuilder: (BuildContext context) => [
                                PopupMenuItem(
                                  value: 'rename',
                                  child: ListTile(
                                    leading: const Icon(Icons.edit),
                                    title: Text(AppLocalizations.of(context)!.rename),
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: ListTile(
                                    leading: const Icon(Icons.delete, color: Colors.red),
                                    title: Text(AppLocalizations.of(context)!.delete),
                                  ),
                                ),
                              ],
                            ),
                          ]
                        ),
                      ),
                      // Pinned Messages (only show for active conversation)
                      if (isSelected && pinnedMessages.isNotEmpty)
                        ...pinnedMessages.map((message) => _buildPinnedMessage(context, message)).toList(),
                    ],
                  );
                },
              ),
            ),
          ),
          // Bottom Navigation
          Material(
            color: navBgColor,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(),
                ListTile(
                  leading: Icon(Icons.settings, key: settingsKey),
                  title: Text(AppLocalizations.of(context)!.settings),
                  onTap: () => showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return SettingsModal(
                        currentTheme: currentTheme,
                        currentLocale: currentLocale,
                        setTheme: setTheme,
                        setLanguage: setLanguage,
                        deleteAllMessagesAndSettings: deleteAllMessagesAndSettings,
                        onShowOnboarding: onShowOnboarding,
                      );
                    },
                  ),
                ),
                if (launchChaTUStatsURL != null)
                  ListTile(
                    leading: const Icon(Icons.query_stats),
                    title: Text(AppLocalizations.of(context)!.statistics),
                    onTap: launchChaTUStatsURL,
                  ),
                ListTile(
                  leading: const Icon(Icons.balance),
                  title: Text(AppLocalizations.of(context)!.imprint),
                  onTap: () => ImprintModal.showImprintModal(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RenameDialog extends StatefulWidget {
  final String title;
  final String initialValue;
  final String hintText;
  final ValueChanged<String> onConfirm;

  const _RenameDialog({
    required this.title,
    required this.initialValue,
    required this.hintText,
    required this.onConfirm,
  });

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _focusNode = FocusNode();
    _focusNode.onKeyEvent = (FocusNode node, KeyEvent event) {
      if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.escape) {
        Navigator.of(context).pop();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    };
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _confirm() {
    widget.onConfirm(_controller.text);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        focusNode: _focusNode,
        autofocus: true,
        decoration: InputDecoration(hintText: widget.hintText),
        onSubmitted: (_) => _confirm(),
      ),
      actions: <Widget>[
        TextButton(
          child: Text(AppLocalizations.of(context)!.cancel),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        TextButton(
          child: Text(AppLocalizations.of(context)!.rename),
          onPressed: _confirm,
        ),
      ],
    );
  }
}
