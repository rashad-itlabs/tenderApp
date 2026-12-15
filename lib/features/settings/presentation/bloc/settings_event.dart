part of 'settings_bloc.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

final class SettingsThemeChanged extends SettingsEvent {
  const SettingsThemeChanged(this.theme);

  final AppThemePreference theme;

  @override
  List<Object?> get props => [theme];
}

final class SettingsLanguageChanged extends SettingsEvent {
  const SettingsLanguageChanged(this.languageCode);

  final String languageCode;

  @override
  List<Object?> get props => [languageCode];
}
