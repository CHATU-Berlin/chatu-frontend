import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:convert';

import '../models/conversation.dart';
import 'conversation_repository_native.dart' if (dart.library.html) 'conversation_repository_web.dart';

class ConversationRepository {
  final Box<Conversation> conversationBox;

  ConversationRepository._(this.conversationBox);

  static Future<ConversationRepository> create() async {
    final box = await Hive.openBox<Conversation>('conversationsBox');
    return ConversationRepository._(box);
  }

  List<Conversation> getAllConversations() => conversationBox.values.toList();

  Future<void> addConversation(Conversation conversation) async {
    await conversationBox.add(conversation);
  }

  Future<void> updateConversation(Conversation conversation) async {
    await conversation.save();
  }

  Future<void> removeConversation(Conversation conversation) async {
    await conversation.delete();
  }

  Future<void> clearConversations() async {
    await conversationBox.clear();
  }

  Future<String> exportConversationsToJson() async {
    List<Map<String, dynamic>> conversationsJson = getAllConversations().map((conversation) {
      return {
        "id": conversation.id,
        "started": conversation.started.toIso8601String(),
        "name": conversation.name,
        "messages": conversation.messages.map((message) {
          return {
            "owner": message.owner,
            "timestamp": message.timestamp.toIso8601String(),
            "content": message.content,
            "type": message.type,
          };
        }).toList(),
      };
    }).toList();
    return jsonEncode(conversationsJson);
  }

  Future<void> saveJsonToFile() async {
    String jsonData = await exportConversationsToJson();
    await saveJsonToFileImpl(jsonData);
  }
}
