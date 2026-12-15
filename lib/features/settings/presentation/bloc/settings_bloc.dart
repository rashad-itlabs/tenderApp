import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/settings_repository.dart';

part 'settings_event.dart';
part 'settings_state.dart';

/// Tema və dil (tətbiq səviyyəsində).
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._repository)
      : super(SettingsState(theme: _repository.theme, languageCode: _repository.languageCode)) {
    on<SettingsThemeChanged>(_onThemeChanged);
    on<SettingsLanguageChanged>(_onLanguageChanged);
  }

  final SettingsRepository _repository;

  Future<void> _onThemeChanged(SettingsThemeChanged event, Emitter<SettingsState> emit) async {
    emit(state.copyWith(theme: event.theme));
    await _repository.setTheme(event.theme);
  }

  Future<void> _onLanguageChanged(SettingsLanguageChanged event, Emitter<SettingsState> emit) async {
    if (!SupportedLanguages.codes.contains(event.languageCode)) return;
    emit(state.copyWith(languageCode: event.languageCode));
    await _repository.setLanguage(event.languageCode);
  }
}
