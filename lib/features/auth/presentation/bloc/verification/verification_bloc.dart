import 'dart:async';
import 'dart:math' as math;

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
  VerificationBloc(this._repository, RegistrationTicket ticket) : super(VerificationState.initial(ticket)) {
    on<VerificationStarted>((e, emit) {
      if (!ticket.smsVerified) _startTimer(validFor: ticket.otpValidFor, resendAfter: ticket.resendAfter);
    });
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
  DateTime _expiresAt = DateTime.now();
  DateTime _resendAt = DateTime.now();

  String get _email => state.ticket.email;

  void _startTimer({required Duration validFor, required Duration resendAfter}) {
    _timer?.cancel();
    final now = DateTime.now();
    _expiresAt = now.add(validFor);
    _resendAt = now.add(resendAfter);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => add(const _VerificationTicked()));
  }

  void _onTicked(_VerificationTicked event, Emitter<VerificationState> emit) {
    final now = DateTime.now();
    final left = math.max(0, _expiresAt.difference(now).inSeconds);
    final resendLeft = math.max(0, _resendAt.difference(now).inSeconds);
    if (left == 0 && resendLeft == 0) _timer?.cancel();
    emit(state.copyWith(secondsLeft: left, resendSecondsLeft: resendLeft));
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
    final result = await _repository.verifySms(_email, state.code);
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
    final result = await _repository.resendSms(_email);
    switch (result) {
      case Ok():
        _startTimer(validFor: AppConstants.otpLifetime, resendAfter: AppConstants.otpResendCooldown);
        emit(state.copyWith(
          busy: VerificationBusy.none,
          code: '',
          secondsLeft: AppConstants.otpLifetime.inSeconds,
          resendSecondsLeft: AppConstants.otpResendCooldown.inSeconds,
          message: Notice(VerificationMessage.codeSent),
        ));
      case Err(:final failure):
        emit(state.copyWith(busy: VerificationBusy.none, failure: Notice(failure)));
    }
  }

  Future<void> _onEmailResent(VerificationEmailResent event, Emitter<VerificationState> emit) async {
    emit(state.copyWith(busy: VerificationBusy.resendEmail));
    final result = await _repository.resendEmail(_email);
    switch (result) {
      case Ok():
        emit(state.copyWith(busy: VerificationBusy.none, message: Notice(VerificationMessage.emailSent)));
      case Err(:final failure):
        emit(state.copyWith(busy: VerificationBusy.none, failure: Notice(failure)));
    }
  }

  Future<void> _onEmailChecked(VerificationEmailChecked event, Emitter<VerificationState> emit) async {
    if (state.emailVerified || state.busy != VerificationBusy.none) return;
    emit(state.copyWith(busy: VerificationBusy.checkEmail));
    final result = await _repository.checkEmailVerified(_email);
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(
          busy: VerificationBusy.none,
          emailVerified: value,
          message: value || event.silent ? null : Notice(VerificationMessage.emailStillPending),
        ));
      case Err(:final failure):
        emit(state.copyWith(busy: VerificationBusy.none, failure: event.silent ? null : Notice(failure)));
    }
  }

  Future<void> _onCompleted(VerificationCompleted event, Emitter<VerificationState> emit) async {
    if (!state.allVerified) return;
    emit(state.copyWith(busy: VerificationBusy.completing));
    final result = await _repository.completeRegistration(_email);
    switch (result) {
      case Ok(:final value):
        switch (value) {
          case LoggedIn():
            emit(state.copyWith(
              busy: VerificationBusy.none,
              completion: Notice(VerificationCompletion.loggedIn),
            ));
          case AwaitingApproval():
            emit(state.copyWith(
              busy: VerificationBusy.none,
              completion: Notice(VerificationCompletion.awaitingApproval),
            ));
          case NeedsVerification(:final ticket):
            // Server təsdiqlərdən birini hələ görmür.
            emit(state.copyWith(
              busy: VerificationBusy.none,
              smsVerified: ticket.smsVerified,
              emailVerified: ticket.emailVerified,
            ));
          // Silinmiş hesab bərpa ekranını girişdə görür.
          case PendingDeletion() || null:
            emit(state.copyWith(
              busy: VerificationBusy.none,
              completion: Notice(VerificationCompletion.loginRequired),
            ));
        }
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
