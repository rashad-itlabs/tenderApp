enum AppThemePreference { system, light, dark }

abstract final class SupportedLanguages {
  static const codes = ['az', 'ru', 'en'];
  static const fallback = 'az';

  /// Hər dil öz adı ilə göstərilir.
  static const nativeNames = {'az': 'Azərbaycan', 'ru': 'Русский', 'en': 'English'};

  /// Telefonun dillərindən dəstəklənən birincisi, yoxdursa — Azərbaycan dili.
  static String resolve(Iterable<String> preferred) => preferred.firstWhere(codes.contains, orElse: () => fallback);
}

abstract interface class SettingsRepository {
  AppThemePreference get theme;

  /// `null` — sistem dili (dəstəklənirsə), əks halda Azərbaycan dili.
  String? get languageCode;

  Future<void> setTheme(AppThemePreference theme);

  Future<void> setLanguage(String code);
}
