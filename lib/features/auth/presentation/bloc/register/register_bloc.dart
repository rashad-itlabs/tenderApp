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

part 'register_event.dart';
part 'register_state.dart';

/// Qeydiyyat — 1-ci addım (məlumatlar).
class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  RegisterBloc(this._repository) : super(const RegisterState()) {
    on<RegisterFullNameChanged>((e, emit) => emit(state.copyWith(fullName: e.value)));
    on<RegisterVoenChanged>(_onVoenChanged);
    on<RegisterVoenCheckRequested>(_onVoenCheck, transformer: restartable());
    on<RegisterEmailChanged>((e, emit) => emit(state.copyWith(email: e.value)));
    on<RegisterPhoneChanged>((e, emit) => emit(state.copyWith(phone: e.value.replaceAll(RegExp(r'\D'), ''))));
    on<RegisterPasswordChanged>((e, emit) => emit(state.copyWith(password: e.value)));
    on<RegisterSubmitted>(_onSubmitted, transformer: droppable());
  }

  final AuthRepository _repository;

  void _onVoenChanged(RegisterVoenChanged event, Emitter<RegisterState> emit) {
    final voen = event.value.replaceAll(RegExp(r'\D'), '');
    if (voen == state.voen) return;
    emit(state.copyWith(voen: voen, voenStatus: VoenStatus.initial, companyName: ''));
    if (Validators.voen(voen)) add(const RegisterVoenCheckRequested());
  }

  Future<void> _onVoenCheck(RegisterVoenCheckRequested event, Emitter<RegisterState> emit) async {
    final voen = state.voen;
    if (!Validators.voen(voen)) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(voenStatus: VoenStatus.checking));
    final result = await _repository.lookupVoen(voen);
    // İstifadəçi bu arada VÖEN-i dəyişibsə, köhnə cavabı nəzərə almırıq.
    if (state.voen != voen) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(voenStatus: VoenStatus.verified, companyName: value.name));
      case Err(:final failure):
        final notFound = failure.code == FailureCode.voenNotFound;
        emit(state.copyWith(
          voenStatus: notFound ? VoenStatus.notFound : VoenStatus.failure,
          showErrors: notFound ? true : null,
          failure: notFound ? null : Notice(failure),
        ));
    }
  }

  Future<void> _onSubmitted(RegisterSubmitted event, Emitter<RegisterState> emit) async {
    emit(state.copyWith(showErrors: true));
    if (!state.isValid) return;

    emit(state.copyWith(status: FormStatus.submitting));
    final result = await _repository.register(
      RegisterParams(
        fullName: state.fullName,
        voen: state.voen,
        companyName: state.companyName,
        email: state.email,
        phone: '+994${state.phone}',
        password: state.password,
      ),
    );
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: FormStatus.success, ticket: value));
      case Err(:final failure):
        emit(state.copyWith(status: FormStatus.failure, failure: Notice(failure)));
    }
  }
}
