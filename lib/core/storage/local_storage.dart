import 'package:shared_preferences/shared_preferences.dart';

abstract final class StorageKeys {
  static const themeMode = 'settings.theme_mode';
  static const locale = 'settings.locale';
  static const onboardingDone = 'onboarding.done';

  /// Son istifadəçinin profili (şəbəkəsiz açılış üçün). Token burada deyil, `TokenStore`-dadır.
  static const user = 'auth.user';

  /// Oxunmuş bildirişlər: sonuna istifadəçinin id-si əlavə olunur.
  static const readNotifications = 'notifications.read.';

  /// Bazar bölmələrinin açıq olması haqqında serverin son cavabı.
  static const intelAvailable = 'intel.available';
  static const plansAvailable = 'plans.available';
  static const contractsAvailable = 'contracts.available';
  static const contactsAvailable = 'contacts.available';

  /// Tətbiqin hadisələri: ilk açılış deyilibmi və bildirişlərə icazənin deyilən son cavabı.
  static const appOpened = 'events.app_opened';
  static const pushAnswer = 'events.push_answer';

  // Yalnız nümunə rejimi (USE_MOCKS) və testlər üçün.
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
