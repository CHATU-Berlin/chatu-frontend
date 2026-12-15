import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BotIcon extends StatelessWidget {
  final dynamic icon;
  final double size;
  final Color? color;

  const BotIcon({
    super.key,
    required this.icon,
    this.size = 30.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (icon is String) {
      final iconPath = icon as String;
      if (iconPath.endsWith('.svg')) {
        return SvgPicture.asset(
          iconPath,
          width: size,
          height: size,
        );
      } else {
        return Image.asset(
          iconPath,
          width: size,
          height: size,
        );
      }
    } else if (icon is IconData) {
      return Icon(
        icon as IconData,
        size: size,
        color: color,
      );
    }
    return SizedBox(width: size, height: size);
  }
}
