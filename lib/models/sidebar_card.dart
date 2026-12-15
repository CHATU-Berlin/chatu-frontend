import 'package:hive/hive.dart';

part 'sidebar_card.g.dart';

@HiveType(typeId: 3)
class SidebarCard {
  @HiveField(0)
  final String? imgUrl;

  @HiveField(1)
  final String? url;

  @HiveField(2)
  final String? cardDescription;

  @HiveField(3)
  final Map<String, dynamic>? table;

  SidebarCard({
    this.imgUrl,
    this.url,
    this.cardDescription,
    this.table,
  });

  factory SidebarCard.fromJson(Map<String, dynamic> json) {
    return SidebarCard(
      imgUrl: json['img_url'] as String?,
      url: json['url'] as String?,
      cardDescription: json['card_description'] as String?,
      table: json['table'] != null
          ? Map<String, dynamic>.from(json['table'] as Map)
          : null,
    );
  }
}
