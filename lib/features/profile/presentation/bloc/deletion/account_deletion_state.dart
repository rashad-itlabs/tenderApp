part of 'account_deletion_bloc.dart';

enum AccountDeletionStep { warning, password }

final class AccountDeletionState extends Equatable {
  const AccountDeletionState({
    this.status = LoadStatus.initial,
    this.info,
    this.loadFailure,
    this.step = AccountDeletionStep.warning,
    this.password = '',
    this.showErrors = false,
    this.submitting = false,
    this.refusal = '',
    this.lockedSeconds = 0,
    this.failure,
    this.closed,
  });

  final LoadStatus status;
  final AccountDeletion? info;
  final Failure? loadFailure;
  final AccountDeletionStep step;
  final String password;

  /// İlk göndərişdən sonra boş sahənin xətası göstərilir.
  final bool showErrors;
  final bool submitting;

  /// Serverin şifrə sahəsinin altındakı mətni; boş — xəta yoxdur.
  final String refusal;

  /// Cəhdlər bitib: düymənin açılmasına qalan vaxt.
  final int lockedSeconds;

  /// Şəbəkə və server xətası (bildiriş kimi göstərilir).
  final Notice<Failure>? failure;

  /// Hesab bağlandı.
  final AccountClosed? closed;

  FieldError? get passwordError => password.isEmpty ? FieldError.required : null;

  bool get isLocked => lockedSeconds > 0;

  bool get canSubmit => !submitting && !isLocked;

  AccountDeletionState copyWith({
    LoadStatus? status,
    AccountDeletion? info,
    Failure? loadFailure,
    AccountDeletionStep? step,
    String? password,
    bool? showErrors,
    bool? submitting,
    String? refusal,
    int? lockedSeconds,
    Notice<Failure>? failure,
    AccountClosed? closed,
  }) {
    return AccountDeletionState(
      status: status ?? this.status,
      info: info ?? this.info,
      loadFailure: loadFailure ?? this.loadFailure,
      step: step ?? this.step,
      password: password ?? this.password,
      showErrors: showErrors ?? this.showErrors,
      submitting: submitting ?? this.submitting,
      refusal: refusal ?? this.refusal,
      lockedSeconds: lockedSeconds ?? this.lockedSeconds,
      failure: failure ?? this.failure,
      closed: closed ?? this.closed,
    );
  }

  @override
  List<Object?> get props =>
      [status, info, loadFailure, step, password, showErrors, submitting, refusal, lockedSeconds, failure, closed];
}
