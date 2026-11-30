import 'package:shared_preferences/shared_preferences.dart';

/// Stores the small set of appearance preferences owned by this app.
class AppSettingsStore {
  AppSettingsStore._();

  static final instance = AppSettingsStore._();

  static const _darkModeKey = 'travelbuddy_dark_mode_v1';
  static const _largeTextKey = 'travelbuddy_large_text_v1';

  Future<TravelBuddySettings> load() async {
    final preferences = await SharedPreferences.getInstance();
    return TravelBuddySettings(
      darkMode: preferences.getBool(_darkModeKey) ?? false,
      largeText: preferences.getBool(_largeTextKey) ?? false,
    );
  }

  Future<void> save(TravelBuddySettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_darkModeKey, settings.darkMode);
    await preferences.setBool(_largeTextKey, settings.largeText);
  }
}

class TravelBuddySettings {
  const TravelBuddySettings({this.darkMode = false, this.largeText = false});

  final bool darkMode;
  final bool largeText;

  TravelBuddySettings copyWith({bool? darkMode, bool? largeText}) {
    return TravelBuddySettings(
      darkMode: darkMode ?? this.darkMode,
      largeText: largeText ?? this.largeText,
    );
  }
}
