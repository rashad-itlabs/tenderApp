import 'dart:async';
import 'dart:math' as math;

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../../../core/utils/field_error.dart';
import '../../../../auth/domain/entities/user.dart';
import '../../../domain/entities/account_deletion.dart';
import '../../../domain/repositories/profile_repository.dart';

part 'account_deletion_event.dart';
part 'account_deletion_state.dart';

/// "Hesabı sil": əvvəl nə silinəcəyi, sonra şifrə. Hesab bağlananda sessiyanı `AuthBloc` silir.
class AccountDeletionBloc extends Bloc<AccountDeletionEvent, AccountDeletionState> {
  AccountDeletionBloc(this._repository) : super(const AccountDeletionState()) {
    on<AccountDeletionStarted>(_onStarted, transformer: restartable());
    on<AccountDeletionContinued>((_, emit) => emit(state.copyWith(step: AccountDeletionStep.password)));
    on<AccountDeletionBack>(_onBack);
    on<AccountDeletionPasswordChanged>(_onPasswordChanged);
    on<AccountDeletionSubmitted>(_onSubmitted, transformer: droppable());
    on<_AccountDeletionTicked>(_onTicked);
  }

  final ProfileRepository _repository;
  Timer? _timer;
  DateTime _lockedUntil = DateTime.now();

  Future<void> _onStarted(AccountDeletionStarted event, Emitter<AccountDeletionState> emit) async {
    if (state.info == null) emit(state.copyWith(status: LoadStatus.loading));
    switch (await _repository.getDeletion()) {
      case Ok(:final value):
        emit(state.copyWith(status: LoadStatus.success, info: value));
      case Err(:final failure):
        // Səbəb artıq ekrandadırsa, təkrar yükləmənin xətası onu silmir.
        if (state.info == null) emit(state.copyWith(status: LoadStatus.failure, loadFailure: failure));
    }
  }

  void _onBack(AccountDeletionBack event, Emitter<AccountDeletionState> emit) {
    if (state.submitting) return;
    emit(state.copyWith(step: AccountDeletionStep.warning, password: '', showErrors: false, refusal: _keptRefusal));
  }

  void _onPasswordChanged(AccountDeletionPasswordChanged event, Emitter<AccountDeletionState> emit) =>
      emit(state.copyWith(password: event.value, refusal: _keptRefusal));

  /// Düymə bağlıdırsa, səbəbi görünməyə davam edir; bağlı deyilsə, yeni yazılan simvol onu silir.
  String get _keptRefusal => state.isLocked ? state.refusal : '';

  Future<void> _onSubmitted(AccountDeletionSubmitted event, Emitter<AccountDeletionState> emit) async {
    if (!state.canSubmit) return;
    if (state.password.isEmpty) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    emit(state.copyWith(submitting: true, refusal: ''));
    switch (await _repository.deleteAccount(state.password)) {
      case Ok(value: AccountDeleted(:final closed)):
        // Yeni ekran açılana qədər düymə bağlı qalır.
        emit(state.copyWith(closed: closed));
      case Ok(value: PasswordRefused(:final message, :final retryAfter)):
        _lock(retryAfter);
        emit(state.copyWith(submitting: false, refusal: message, lockedSeconds: retryAfter.inSeconds));
      case Ok(value: DeletionBlocked(:final reason)):
        emit(state.copyWith(submitting: false, step: AccountDeletionStep.warning, password: '', info: reason));
        // Başlığı və komandanın adını yalnız birinci ekranın sorğusu verir.
        add(const AccountDeletionStarted());
      case Err(:final failure):
        emit(state.copyWith(submitting: false, failure: Notice(failure)));
    }
  }

  void _lock(Duration wait) {
    _timer?.cancel();
    if (wait <= Duration.zero) return;
    _lockedUntil = DateTime.now().add(wait);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => add(const _AccountDeletionTicked()));
  }

  void _onTicked(_AccountDeletionTicked event, Emitter<AccountDeletionState> emit) {
    final left = math.max(0, (_lockedUntil.difference(DateTime.now()).inMilliseconds / 1000).ceil());
    if (left == 0) _timer?.cancel();
    emit(state.copyWith(lockedSeconds: left, refusal: left == 0 ? '' : null));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
