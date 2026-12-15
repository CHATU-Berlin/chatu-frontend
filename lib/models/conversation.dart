import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'message.dart';

part 'conversation.g.dart';

@HiveType(typeId: 2)
class Conversation extends HiveObject {
  @HiveField(0)
  final DateTime started;

  @HiveField(1)
  final List<Message> messages;

  @HiveField(2)
  final String id;

  @HiveField(3)
  String name = '';

  Conversation({
    String? id,
    DateTime? started,
    List<Message>? messages,
    String? name,
  })  : id = id ?? Uuid().v7(),
        started = started ?? DateTime.now(),
        messages = messages ?? [],
        name = name ?? '';

  void addMessage(Message message) {
    messages.add(message);
    save(); // persist the change in Hive
  }

  void updateMessage(Message message) {
    final index = messages.indexWhere((m) => m.owner == message.owner && m.timestamp == message.timestamp && m.content == message.content);
    if (index != -1) {
      messages[index] = message;
      save();
    } else {
      print('Message not found in conversation');
    }
  }
}
