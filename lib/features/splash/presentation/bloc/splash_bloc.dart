import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../onboarding/domain/repositories/onboarding_repository.dart';
import '../../../settings/domain/repositories/settings_repository.dart';

part 'splash_event.dart';
part 'splash_state.dart';

/// Sessiyanı bərpa edir və növbəti ekranı seçir.
class SplashBloc extends Bloc<SplashEvent, SplashState> {
  SplashBloc(
    this._auth,
    this._onboarding,
    this._settings, {
    this.minDuration = const Duration(milliseconds: 1600),
  }) : super(const SplashState()) {
    on<SplashStarted>(_onStarted, transformer: droppable());
  }

  final AuthRepository _auth;
  final OnboardingRepository _onboarding;
  final SettingsRepository _settings;

  /// Brend animasiyası üçün minimum göstərilmə müddəti.
  final Duration minDuration;

  Future<void> _onStarted(SplashStarted event, Emitter<SplashState> emit) async {
    final (_, session) = await (Future<void>.delayed(minDuration), _auth.restoreSession()).wait;
    final user = session.valueOrNull;
    final SplashDestination destination;
    if (user != null) {
      destination = SplashDestination.home;
    } else if (_settings.languageCode == null) {
      destination = SplashDestination.language;
    } else if (_onboarding.isCompleted) {
      destination = SplashDestination.login;
    } else {
      destination = SplashDestination.onboarding;
    }
    emit(SplashState(destination: destination));
  }
}
