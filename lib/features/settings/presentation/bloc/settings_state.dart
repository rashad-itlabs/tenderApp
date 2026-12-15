part of 'settings_bloc.dart';

final class SettingsState extends Equatable {
  const SettingsState({required this.theme, this.languageCode});

  final AppThemePreference theme;
  final String? languageCode;

  ThemeMode get themeMode => switch (theme) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };

  Locale? get locale => languageCode == null ? null : Locale(languageCode!);

  SettingsState copyWith({AppThemePreference? theme, String? languageCode}) =>
      SettingsState(theme: theme ?? this.theme, languageCode: languageCode ?? this.languageCode);

  @override
  List<Object?> get props => [theme, languageCode];
}
