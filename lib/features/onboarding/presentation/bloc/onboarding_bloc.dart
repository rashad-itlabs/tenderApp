import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/onboarding_repository.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc(this._repository) : super(const OnboardingState()) {
    on<OnboardingPageChanged>((event, emit) => emit(state.copyWith(page: event.page)));
    on<OnboardingFinished>(_onFinished);
  }

  final OnboardingRepository _repository;

  Future<void> _onFinished(OnboardingFinished event, Emitter<OnboardingState> emit) async {
    await _repository.complete();
    emit(state.copyWith(exit: event.toLogin ? OnboardingExit.login : OnboardingExit.register));
  }
}
