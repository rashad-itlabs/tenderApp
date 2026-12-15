import '../../../../core/storage/local_storage.dart';
import '../../domain/repositories/settings_repository.dart';

/// Yalnız lokal saxlanılan tənzimləmələr (server tələb olunmur).
class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._storage);

  final LocalStorage _storage;

  @override
  AppThemePreference get theme {
    final raw = _storage.getString(StorageKeys.themeMode);
    return AppThemePreference.values.firstWhere((e) => e.name == raw, orElse: () => AppThemePreference.system);
  }

  @override
  String? get languageCode {
    final raw = _storage.getString(StorageKeys.locale);
    return SupportedLanguages.codes.contains(raw) ? raw : null;
  }

  @override
  Future<void> setTheme(AppThemePreference theme) => _storage.setString(StorageKeys.themeMode, theme.name);

  @override
  Future<void> setLanguage(String code) => _storage.setString(StorageKeys.locale, code);
}
