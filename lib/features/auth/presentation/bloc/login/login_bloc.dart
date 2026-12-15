import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../../../core/utils/field_error.dart';
import '../../../../../core/utils/validators.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/repositories/auth_repository.dart';

part 'login_event.dart';
part 'login_state.dart';

/// Uğurlu girişdən sonra [AuthBloc] sessiyanı alır, router isə ana səhifəyə keçirir.
/// Təsdiqlənməmiş və ya yoxlanılan hesab üçün növbəti addımı [LoginState.outcome] bildirir.
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc(this._repository) : super(const LoginState()) {
    on<LoginEmailChanged>((e, emit) => emit(state.copyWith(email: e.value)));
    on<LoginPasswordChanged>((e, emit) => emit(state.copyWith(password: e.value)));
    on<LoginRememberToggled>((e, emit) => emit(state.copyWith(remember: !state.remember)));
    on<LoginSubmitted>(_onSubmitted, transformer: droppable());
  }

  final AuthRepository _repository;

  Future<void> _onSubmitted(LoginSubmitted event, Emitter<LoginState> emit) async {
    emit(state.copyWith(showErrors: true));
    if (!state.isValid) return;

    emit(state.copyWith(status: FormStatus.submitting));
    final result = await _repository.login(
      email: state.email,
      password: state.password,
      remember: state.remember,
    );
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: FormStatus.success, outcome: Notice(value)));
      case Err(:final failure):
        emit(state.copyWith(status: FormStatus.failure, failure: Notice(failure)));
    }
  }
}
