import 'package:flutter/material.dart';
import '../colors.dart' as colors;

/// Visual identity configuration for a single bot.
///
/// To add a new bot, simply add an entry to [botConfigs] below.
class BotConfig {
  final String id;
  final String displayName;
  final Color color;
  final dynamic icon;
  final Color? avatarBackgroundColor;

  const BotConfig({
    required this.id,
    required this.displayName,
    required this.color,
    required this.icon,
    this.avatarBackgroundColor,
  });
}

/// Registry of all known bots, keyed by the owner string from [Message.owner].
final Map<String, BotConfig> botConfigs = {
  'mentor': BotConfig(
    id: 'mentor',
    displayName: 'Mentor',
    color: colors.tu_purple,
    icon: Icons.volunteer_activism_outlined,
  ),
  'moses': BotConfig(
    id: 'moses',
    displayName: 'Moses',
    color: colors.tu_red,
    icon: Icons.psychology,
  ),
  'sekretariat': BotConfig(
    id: 'sekretariat',
    displayName: 'Sekretariat',
    color: colors.tu_blue,
    icon: Icons.interpreter_mode, //contact_mail_outlined
  ),
  'smalltalk': BotConfig(
    id: 'smalltalk',
    displayName: 'Smalltalk',
    color: colors.tu_green,
    icon: Icons.mood,
  ),
};

/// Fallback config used for any unknown bot owner string.
final BotConfig defaultBotConfig = BotConfig(
  id: 'unknown',
  displayName: 'Chatu',
  color: colors.tu_light_grey,
  avatarBackgroundColor: colors.white,
  icon: 'assets/chatu_hedgehog.png',
);

/// Look up the [BotConfig] for a given owner string, falling back to
/// [defaultBotConfig] if the owner is not recognized.
BotConfig getBotConfig(String owner) {
  // Existing local conversations can carry the previous owner ID.
  final botId = owner == 'mts' ? 'moses' : owner;
  return botConfigs[botId] ?? defaultBotConfig;
}
