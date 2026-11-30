import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'features/reminders/reminder_banner.dart';
import 'services/app_settings_store.dart';
import 'theme/travel_theme.dart';

class TravelBuddyApp extends StatefulWidget {
  const TravelBuddyApp({super.key});

  @override
  State<TravelBuddyApp> createState() => _TravelBuddyAppState();
}

class _TravelBuddyAppState extends State<TravelBuddyApp> {
  TravelBuddySettings _settings = const TravelBuddySettings();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final saved = await AppSettingsStore.instance.load();
    if (mounted) setState(() => _settings = saved);
  }

  Future<void> _updateSettings(TravelBuddySettings settings) async {
    setState(() => _settings = settings);
    await AppSettingsStore.instance.save(settings);
  }

  ThemeData _themeFor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: travelCyan,
      brightness: brightness,
    ).copyWith(primary: travelCyan, onPrimary: Colors.white);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF101719)
          : travelBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: travelCyan,
        foregroundColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TravelBuddy',
    debugShowCheckedModeBanner: false,
    theme: _themeFor(Brightness.light),
    darkTheme: _themeFor(Brightness.dark),
    themeMode: _settings.darkMode ? ThemeMode.dark : ThemeMode.light,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(_settings.largeText ? 1.18 : 1)),
      child: child ?? const SizedBox.shrink(),
    ),
    home: TravelBuddyReminderOverlay(
      child: TravelBuddyShell(
        settings: _settings,
        onSettingsChanged: _updateSettings,
      ),
    ),
  );
}
