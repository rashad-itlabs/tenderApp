import 'package:shared_preferences/shared_preferences.dart';

abstract final class StorageKeys {
  static const themeMode = 'settings.theme_mode';
  static const locale = 'settings.locale';
  static const onboardingDone = 'onboarding.done';
  static const session = 'auth.session';

  // Mock backend açarları — real API qoşulanda silinəcək.
  static const mockSubscription = 'mock.subscription';
  static const mockSeeded = 'mock.seeded';
  static const mockWatchedCategories = 'mock.watched_categories';
  static const mockSavedTenders = 'mock.saved_tenders';
}

/// SharedPreferences üçün nazik bükücü (testlərdə asan əvəz olunur).
class LocalStorage {
  const LocalStorage(this._prefs);

  final SharedPreferences _prefs;

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) => _prefs.setString(key, value);

  bool? getBool(String key) => _prefs.getBool(key);

  Future<void> setBool(String key, {required bool value}) => _prefs.setBool(key, value);

  List<String>? getStringList(String key) => _prefs.getStringList(key);

  Future<void> setStringList(String key, List<String> value) => _prefs.setStringList(key, value);

  Future<void> remove(String key) => _prefs.remove(key);
}
