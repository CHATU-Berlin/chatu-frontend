import 'package:hive/hive.dart';

part 'button.g.dart';

@HiveType(typeId: 4)
class Button {
  @HiveField(0)
  final int index;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String payload;

  Button({
    required this.index,
    required this.title,
    required this.payload,
  });

  factory Button.fromJson(Map<String, dynamic> json) {
    return Button(
      index: -1,
      title: json['title'] as String,
      payload: json['payload'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'index': index,
      'title': title,
      'payload': payload,
    };
  }
}
