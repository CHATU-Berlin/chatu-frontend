import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:chatu/l10n/app_localizations.dart';
import 'dart:ui' as ui;

import './models/conversation.dart';
import './models/message.dart';
import './models/button.dart';
import './models/sidebar_card.dart';
import './screens/home_page.dart';
import './services/conversation_repository.dart';
import './services/storage_service.dart';
import './colors.dart' as colors;

void main() async {
  await initializeDateFormatting('de', null);
  await initializeDateFormatting('en', null);

  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(MessageAdapter());
  Hive.registerAdapter(ConversationAdapter());
  Hive.registerAdapter(SidebarCardAdapter());
  Hive.registerAdapter(ButtonAdapter());

  final Uri uri = Uri.base;
  runApp(MyApp(
    queryParameters: uri.queryParameters,
    proxyUrl: uri.queryParameters['proxy'],
  ));
}

class MyApp extends StatefulWidget {
  final Map<String, String> queryParameters;
  final String? proxyUrl;

  const MyApp({super.key, required this.queryParameters, required this.proxyUrl});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _currentTheme = 'system';
  String _currentLocale = 'system';
  bool _hasSeenPrivacyModal = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  void _loadPreferences() async {
    final results = await Future.wait([
      StorageService.loadTheme(),
      StorageService.loadLanguage(),
      StorageService.loadPrivacyModalSeen(),
    ]);

    setState(() {
      _currentTheme = results[0] as String;
      _currentLocale = results[1] as String;
      _hasSeenPrivacyModal = results[2] as bool;
    });
  }

  void _setTheme(String theme) {
    setState(() {
      _currentTheme = theme;
    });
    StorageService.saveTheme(theme);
  }

  void _setLanguage(String languageCode) {
    setState(() {
      _currentLocale = languageCode;
    });
    StorageService.saveLanguage(languageCode);
  }

  void _setPrivacyModalSeen() {
    setState(() {
      _hasSeenPrivacyModal = true;
    });

    StorageService.savePrivacyModalSeen(true);
  }

  void _deleteAllSettings() async {
    StorageService.resetAllSettings();

    setState(() {
      _currentTheme = 'system'; // Reset to default theme
      _currentLocale = 'system'; // Reset to default locale
      _hasSeenPrivacyModal = false; // Reset to default privacy modal state
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CHATU Bot',
      theme: ThemeData(
        colorSchemeSeed: colors.primary,
        brightness: Brightness.light,
        useMaterial3: true,
        scaffoldBackgroundColor: colors.backgroundLightTheme,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          foregroundColor: colors.black,
        ),
        drawerTheme: DrawerThemeData(
          backgroundColor: colors.backgroundLightTheme,
        ),
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: colors.primary,
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: colors.backgroundDarkTheme,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          foregroundColor: colors.white,
        ),
        drawerTheme: DrawerThemeData(
          backgroundColor: colors.backgroundDarkTheme,
        ),
      ),
      themeMode: _currentTheme == 'system' ? ThemeMode.system : _currentTheme == 'light' ? ThemeMode.light : ThemeMode.dark,
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: _currentLocale == 'system' ? ui.window.locale : Locale(_currentLocale),
      home: HomePage(
        currentTheme: _currentTheme,
        setTheme: _setTheme,
        currentLocale: _currentLocale,
        setLanguage: _setLanguage,
        hasSeenPrivacyModal: _hasSeenPrivacyModal,
        setPrivacyModalSeen: _setPrivacyModalSeen,
        deleteAllSettings: _deleteAllSettings,
        queryParameters: widget.queryParameters,
        proxyUrl: widget.proxyUrl,
      ),
    );
  }
}
