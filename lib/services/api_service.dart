import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../config/deployment.dart';
import '../models/message.dart';

Future<List<Message>> sendMessage(String message, String senderId, Function(String) setLanguage) async {
  final response = await http.post(
    backendEndpoint(['webhooks', 'rest', 'webhook']),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{'message': message, 'sender': senderId}),
  );

  if (response.statusCode == 200) {
    final List<dynamic> jsonResponse = jsonDecode(response.body);
    List<Message> messages = [];
    for (var item in jsonResponse) {
      if (item.containsKey('custom') && item['custom'].containsKey('app')) {
        var custom = item['custom'];

        dynamic customMarkdownRaw = custom['markdown'];
        Map<String, dynamic>? customMarkdown;
        if (customMarkdownRaw is Map<String, dynamic>) {
          customMarkdown = customMarkdownRaw;
        } else {
          debugPrint("discarding message; response does not contain a parsable markdown field");
          continue;
        }

        dynamic customSidebarRaw = custom['sidebar'];
        Map<String, dynamic>? customSidebar;
        if (customSidebarRaw is Map<String, dynamic>) {
          customSidebar = customSidebarRaw;
        } else {
          customSidebar = null;
        }

        String owner = custom['bot'] ?? '';

        final message = Message.fromJson(custom['message_id'], customMarkdown, customSidebar, owner);

        if (message.content.startsWith('Wir werden ab jetzt auf deutsch')) {
          setLanguage('de');
        } else if (message.content.startsWith("We'll talk to you in english")) {
          setLanguage('en');
        }

        if (message.type != "html") {
          messages.add(message);
        } else {
          debugPrint("discarding message of type ${message.type}");
        }
      }
    }
    return messages;
  } else {
    throw Exception('Failed to send message');
  }
}

Future<void> setLanguage(String isoCode, String senderId) async {
  String language = 'english';

  if (isoCode == 'de') {
    language = 'deutsch';
  }

  final response = await http.post(
    backendEndpoint(['conversations', senderId, 'tracker', 'events']),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{'event': 'slot', 'name': 'language', 'value': language}),
  );

  if (response.statusCode != 200) {
    throw Exception('Failed to set language');
  }
}

Future<void> sendFeedback(String messageId, String conversationId, String feedbackMessage) async {
  final response = await http.post(
    backendEndpoint(['webhooks', 'rest', 'webhook']),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{'message': "/feedback_${feedbackMessage}{\"message_id\":\"${messageId}\"}", 'sender': conversationId}),
  );

  if (response.statusCode == 200) {
    debugPrint('Feedback sent successfully!');
  } else {
    throw Exception('Failed to send feedback');
  }
}
