part of 'verification_bloc.dart';

/// Hansı əməliyyatın icra olunduğu (düymələrdə yüklənmə göstəricisi üçün).
enum VerificationBusy { none, sms, resendSms, resendEmail, checkEmail, completing }

enum VerificationMessage { codeSent, emailSent, emailStillPending }

final class VerificationState extends Equatable {
  const VerificationState({
    required this.ticket,
    required this.secondsLeft,
    this.code = '',
    this.smsVerified = false,
    this.emailVerified = false,
    this.busy = VerificationBusy.none,
    this.completed = false,
    this.message,
    this.failure,
  });

  final RegistrationTicket ticket;
  final int secondsLeft;
  final String code;
  final bool smsVerified;
  final bool emailVerified;
  final VerificationBusy busy;

  /// Sessiya açıldı — ödəniş addımına keçmək olar.
  final bool completed;
  final Notice<VerificationMessage>? message;
  final Notice<Failure>? failure;

  static const total = 2;

  int get done => (smsVerified ? 1 : 0) + (emailVerified ? 1 : 0);

  bool get allVerified => smsVerified && emailVerified;

  bool get isCodeExpired => secondsLeft <= 0;

  VerificationState copyWith({
    int? secondsLeft,
    String? code,
    bool? smsVerified,
    bool? emailVerified,
    VerificationBusy? busy,
    bool? completed,
    Notice<VerificationMessage>? message,
    Notice<Failure>? failure,
  }) {
    return VerificationState(
      ticket: ticket,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      code: code ?? this.code,
      smsVerified: smsVerified ?? this.smsVerified,
      emailVerified: emailVerified ?? this.emailVerified,
      busy: busy ?? this.busy,
      completed: completed ?? this.completed,
      message: message ?? this.message,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props =>
      [ticket, secondsLeft, code, smsVerified, emailVerified, busy, completed, message, failure];
}
