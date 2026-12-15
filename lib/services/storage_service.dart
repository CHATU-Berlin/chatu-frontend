import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String themeKey = "theme";
  static const String languageKey = "languageCode";
  static const String privacyModalKey = "hasSeenPrivacyModal";
  static const String sidebarWidthKey = "sidebarWidth";
  static const String onboardingCompletedKey = "onboardingCompleted";

  /// Cached SharedPreferences instance — avoids repeated async lookups.
  static SharedPreferences? _prefs;

  /// Returns the cached instance, or initializes it once on first call.
  static Future<SharedPreferences> _getPrefs() async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  static Future<void> saveTheme(String theme) async {
    final prefs = await _getPrefs();
    await prefs.setString(themeKey, theme);
  }

  static Future<String> loadTheme() async {
    final prefs = await _getPrefs();
    return prefs.getString(themeKey) ?? "system";
  }

  static Future<void> saveLanguage(String languageCode) async {
    final prefs = await _getPrefs();
    await prefs.setString(languageKey, languageCode);
  }

  static Future<String> loadLanguage() async {
    final prefs = await _getPrefs();
    return prefs.getString(languageKey) ?? "system";
  }

  static Future<void> savePrivacyModalSeen(bool hasSeen) async {
    final prefs = await _getPrefs();
    await prefs.setBool(privacyModalKey, hasSeen);
  }

  static Future<bool> loadPrivacyModalSeen() async {
    final prefs = await _getPrefs();
    return prefs.getBool(privacyModalKey) ?? false;
  }

  static Future<void> saveSidebarWidth(double width) async {
    final prefs = await _getPrefs();
    await prefs.setDouble(sidebarWidthKey, width);
  }

  static Future<double> loadSidebarWidth() async {
    final prefs = await _getPrefs();
    return prefs.getDouble(sidebarWidthKey) ?? 300.0;  // Default 300px
  }

  static Future<void> saveOnboardingCompleted(bool completed) async {
    final prefs = await _getPrefs();
    await prefs.setBool(onboardingCompletedKey, completed);
  }

  static Future<bool> loadOnboardingCompleted() async {
    final prefs = await _getPrefs();
    return prefs.getBool(onboardingCompletedKey) ?? false;
  }

  static Future<void> resetAllSettings() async {
    final prefs = await _getPrefs();
    await prefs.clear();
  }
}