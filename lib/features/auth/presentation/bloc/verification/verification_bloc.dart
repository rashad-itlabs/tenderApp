import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/repositories/auth_repository.dart';

part 'verification_event.dart';
part 'verification_state.dart';

/// Qeydiyyat — 2-ci addım: SMS OTP və e-poçt təsdiqi.
class VerificationBloc extends Bloc<VerificationEvent, VerificationState> {
  VerificationBloc(this._repository, RegistrationTicket ticket)
      : super(VerificationState(ticket: ticket, secondsLeft: AppConstants.otpLifetime.inSeconds)) {
    on<VerificationStarted>((e, emit) => _startTimer());
    on<_VerificationTicked>(_onTicked);
    on<VerificationCodeChanged>(_onCodeChanged);
    on<VerificationSmsSubmitted>(_onSmsSubmitted, transformer: droppable());
    on<VerificationSmsResent>(_onSmsResent, transformer: droppable());
    on<VerificationEmailResent>(_onEmailResent, transformer: droppable());
    on<VerificationEmailChecked>(_onEmailChecked, transformer: droppable());
    on<VerificationCompleted>(_onCompleted, transformer: droppable());
  }

  final AuthRepository _repository;
  Timer? _timer;
  DateTime _expiresAt = DateTime.now().add(AppConstants.otpLifetime);

  String get _ticketId => state.ticket.id;

  void _startTimer() {
    _timer?.cancel();
    _expiresAt = DateTime.now().add(AppConstants.otpLifetime);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => add(const _VerificationTicked()));
  }

  void _onTicked(_VerificationTicked event, Emitter<VerificationState> emit) {
    final left = _expiresAt.difference(DateTime.now()).inSeconds;
    if (left <= 0) _timer?.cancel();
    emit(state.copyWith(secondsLeft: left.clamp(0, AppConstants.otpLifetime.inSeconds)));
  }

  void _onCodeChanged(VerificationCodeChanged event, Emitter<VerificationState> emit) {
    final code = event.code.replaceAll(RegExp(r'\D'), '');
    emit(state.copyWith(code: code));
    // Bütün rəqəmlər daxil edildikdə avtomatik yoxlayırıq.
    if (code.length == AppConstants.otpLength && !state.smsVerified) add(const VerificationSmsSubmitted());
  }

  Future<void> _onSmsSubmitted(VerificationSmsSubmitted event, Emitter<VerificationState> emit) async {
    if (state.smsVerified || state.code.length != AppConstants.otpLength) return;
    if (state.isCodeExpired) {
      emit(state.copyWith(failure: Notice(const Failure(FailureCode.otpExpired))));
      return;
    }
    emit(state.copyWith(busy: VerificationBusy.sms));
    final result = await _repository.verifySms(_ticketId, state.code);
    switch (result) {
      case Ok():
        _timer?.cancel();
        emit(state.copyWith(busy: VerificationBusy.none, smsVerified: true));
      case Err(:final failure):
        emit(state.copyWith(busy: VerificationBusy.none, code: '', failure: Notice(failure)));
    }
  }

  Future<void> _onSmsResent(VerificationSmsResent event, Emitter<VerificationState> emit) async {
    emit(state.copyWith(busy: VerificationBusy.resendSms));
    final result = await _repository.resendSms(_ticketId);
    switch (result) {
      case Ok():
        _startTimer();
        emit(state.copyWith(
          busy: VerificationBusy.none,
          code: '',
          secondsLeft: AppConstants.otpLifetime.inSeconds,
          message: Notice(VerificationMessage.codeSent),
        ));
      case Err(:final failure):
        emit(state.copyWith(busy: VerificationBusy.none, failure: Notice(failure)));
    }
  }

  Future<void> _onEmailResent(VerificationEmailResent event, Emitter<VerificationState> emit) async {
    emit(state.copyWith(busy: VerificationBusy.resendEmail));
    final result = await _repository.resendEmail(_ticketId);
    switch (result) {
      case Ok():
        emit(state.copyWith(busy: VerificationBusy.none, message: Notice(VerificationMessage.emailSent)));
      case Err(:final failure):
        emit(state.copyWith(busy: VerificationBusy.none, failure: Notice(failure)));
    }
  }

  Future<void> _onEmailChecked(VerificationEmailChecked event, Emitter<VerificationState> emit) async {
    if (state.emailVerified) return;
    emit(state.copyWith(busy: VerificationBusy.checkEmail));
    final result = await _repository.checkEmailVerified(_ticketId);
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(
          busy: VerificationBusy.none,
          emailVerified: value,
          message: value ? null : Notice(VerificationMessage.emailStillPending),
        ));
      case Err(:final failure):
        emit(state.copyWith(busy: VerificationBusy.none, failure: Notice(failure)));
    }
  }

  Future<void> _onCompleted(VerificationCompleted event, Emitter<VerificationState> emit) async {
    if (!state.allVerified) return;
    emit(state.copyWith(busy: VerificationBusy.completing));
    final result = await _repository.completeRegistration(_ticketId);
    switch (result) {
      case Ok():
        emit(state.copyWith(busy: VerificationBusy.none, completed: true));
      case Err(:final failure):
        emit(state.copyWith(busy: VerificationBusy.none, failure: Notice(failure)));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
