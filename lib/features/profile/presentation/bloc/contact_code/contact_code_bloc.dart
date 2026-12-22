import 'dart:async';
import 'dart:math' as math;

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../domain/entities/contact_code.dart';
import '../../../domain/repositories/profile_repository.dart';

part 'contact_code_event.dart';
part 'contact_code_state.dart';

/// Yeni nömrənin SMS kodu və ya yeni ünvanın məktub kodu. Birinci kod pəncərə açılmazdan əvvəl göndərilib.
class ContactCodeBloc extends Bloc<ContactCodeEvent, ContactCodeState> {
  ContactCodeBloc(this._repository, ContactCode sent) : super(ContactCodeState.of(sent)) {
    on<ContactCodeStarted>((_, _) => _startTimer(sent));
    on<_ContactCodeTicked>(_onTicked);
    on<ContactCodeChanged>(_onChanged);
    on<ContactCodeSubmitted>(_onSubmitted, transformer: droppable());
    on<ContactCodeResent>(_onResent, transformer: droppable());
  }

  final ProfileRepository _repository;
  Timer? _timer;
  DateTime _expiresAt = DateTime.now();
  DateTime _resendAt = DateTime.now();

  void _startTimer(ContactCode sent) {
    _timer?.cancel();
    final now = DateTime.now();
    _expiresAt = now.add(sent.validFor);
    _resendAt = now.add(sent.resendAfter);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => add(const _ContactCodeTicked()));
  }

  void _onTicked(_ContactCodeTicked event, Emitter<ContactCodeState> emit) {
    final now = DateTime.now();
    final left = math.max(0, _expiresAt.difference(now).inSeconds);
    final resendLeft = math.max(0, _resendAt.difference(now).inSeconds);
    if (left == 0 && resendLeft == 0) _timer?.cancel();
    emit(state.ticked(secondsLeft: left, resendSecondsLeft: resendLeft));
  }

  void _onChanged(ContactCodeChanged event, Emitter<ContactCodeState> emit) {
    // Yoxlama gedərkən sahə söndürülmür: fokus itərdi, yanlış koddan sonra yenidən toxunmaq lazım gələrdi.
    if (state.busy == ContactCodeBusy.confirm || state.confirmed) return;
    final code = event.code.replaceAll(RegExp(r'\D'), '');
    if (code == state.code) return;
    emit(state.copyWith(code: code));
    // Bütün rəqəmlər daxil edildikdə avtomatik yoxlayırıq.
    if (state.canSubmit) add(const ContactCodeSubmitted());
  }

  Future<void> _onSubmitted(ContactCodeSubmitted event, Emitter<ContactCodeState> emit) async {
    if (!state.canSubmit) return;
    emit(state.copyWith(busy: ContactCodeBusy.confirm));
    final result = await _repository.confirmCode(state.channel, state.code);
    switch (result) {
      case Ok():
        _timer?.cancel();
        emit(state.copyWith(busy: ContactCodeBusy.none, confirmed: true));
      case Err(:final failure):
        final over = failure.code == FailureCode.otpExpired || failure.code == FailureCode.otpAttempts;
        if (over) _timer?.cancel(); // bu kod daha keçmir: yenisini gözləmədən istəmək olar
        emit(state.copyWith(
          busy: ContactCodeBusy.none,
          // İnternet kəsilibsə, düzgün kodu yenidən yazmaq lazım deyil.
          code: failure.code == FailureCode.network ? null : '',
          secondsLeft: over ? 0 : null,
          resendSecondsLeft: over ? 0 : null,
          failure: failure,
        ));
    }
  }

  Future<void> _onResent(ContactCodeResent event, Emitter<ContactCodeState> emit) async {
    if (!state.canResend) return;
    emit(state.copyWith(busy: ContactCodeBusy.resend));
    final result = await _repository.requestCode(state.channel, state.to);
    switch (result) {
      case Ok(:final value):
        _startTimer(value);
        emit(state.copyWith(
          busy: ContactCodeBusy.none,
          code: '',
          secondsLeft: value.validFor.inSeconds,
          resendSecondsLeft: value.resendAfter.inSeconds,
        ));
      case Err(:final failure):
        emit(state.copyWith(busy: ContactCodeBusy.none, failure: failure));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
