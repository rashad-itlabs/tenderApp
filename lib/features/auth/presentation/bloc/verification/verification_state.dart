part of 'verification_bloc.dart';

/// Hansı əməliyyatın icra olunduğu (düymələrdə yüklənmə göstəricisi üçün).
enum VerificationBusy { none, sms, resendSms, resendEmail, checkEmail, completing }

enum VerificationCompletion {
  /// Sessiya açıldı — paket seçiminə keçmək olar.
  loggedIn,

  /// Hesabı əməkdaş yoxlayır.
  awaitingApproval,

  /// Şifrə yaddaşda qalmayıb: istifadəçi özü daxil olmalıdır.
  loginRequired,
}

enum VerificationMessage { codeSent, emailSent, emailStillPending }

final class VerificationState extends Equatable {
  const VerificationState({
    required this.ticket,
    required this.secondsLeft,
    required this.resendSecondsLeft,
    required this.smsVerified,
    required this.emailVerified,
    this.code = '',
    this.busy = VerificationBusy.none,
    this.completion,
    this.message,
    this.failure,
  });

  VerificationState.initial(RegistrationTicket ticket)
      : this(
          ticket: ticket,
          secondsLeft: ticket.otpValidFor.inSeconds,
          resendSecondsLeft: ticket.resendAfter.inSeconds,
          smsVerified: ticket.smsVerified,
          emailVerified: ticket.emailVerified,
        );

  final RegistrationTicket ticket;

  /// Kodun etibarlılıq müddəti.
  final int secondsLeft;

  /// Yeni kod istəməyə qalan vaxt.
  final int resendSecondsLeft;
  final String code;
  final bool smsVerified;
  final bool emailVerified;
  final VerificationBusy busy;

  /// Təsdiqlərdən sonrakı girişin nəticəsi.
  final Notice<VerificationCompletion>? completion;
  final Notice<VerificationMessage>? message;
  final Notice<Failure>? failure;

  static const total = 2;

  int get done => (smsVerified ? 1 : 0) + (emailVerified ? 1 : 0);

  bool get allVerified => smsVerified && emailVerified;

  bool get isCodeExpired => secondsLeft <= 0;

  bool get canResendSms => resendSecondsLeft <= 0 && busy != VerificationBusy.resendSms;

  VerificationState copyWith({
    int? secondsLeft,
    int? resendSecondsLeft,
    String? code,
    bool? smsVerified,
    bool? emailVerified,
    VerificationBusy? busy,
    Notice<VerificationCompletion>? completion,
    Notice<VerificationMessage>? message,
    Notice<Failure>? failure,
  }) {
    return VerificationState(
      ticket: ticket,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      resendSecondsLeft: resendSecondsLeft ?? this.resendSecondsLeft,
      code: code ?? this.code,
      smsVerified: smsVerified ?? this.smsVerified,
      emailVerified: emailVerified ?? this.emailVerified,
      busy: busy ?? this.busy,
      completion: completion ?? this.completion,
      message: message ?? this.message,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
        ticket,
        secondsLeft,
        resendSecondsLeft,
        code,
        smsVerified,
        emailVerified,
        busy,
        completion,
        message,
        failure,
      ];
}
