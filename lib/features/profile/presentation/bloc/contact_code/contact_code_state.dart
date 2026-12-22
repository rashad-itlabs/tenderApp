part of 'contact_code_bloc.dart';

/// Hansı sorğunun getdiyi (düymələrdə yüklənmə göstəricisi üçün).
enum ContactCodeBusy { none, confirm, resend }

final class ContactCodeState extends Equatable {
  const ContactCodeState({
    required this.channel,
    required this.to,
    required this.secondsLeft,
    required this.resendSecondsLeft,
    this.code = '',
    this.busy = ContactCodeBusy.none,
    this.confirmed = false,
    this.failure,
  });

  ContactCodeState.of(ContactCode sent)
      : this(
          channel: sent.channel,
          to: sent.to,
          secondsLeft: sent.validFor.inSeconds,
          resendSecondsLeft: sent.resendAfter.inSeconds,
        );

  final ContactChannel channel;

  /// Kodun getdiyi nömrə və ya ünvan.
  final String to;

  /// Kodun etibarlılıq müddəti.
  final int secondsLeft;

  /// Yeni kod istəməyə qalan vaxt.
  final int resendSecondsLeft;
  final String code;
  final ContactCodeBusy busy;

  /// Nömrə və ya ünvan dəyişib, pəncərə bağlanır.
  final bool confirmed;

  /// Kod xanalarının altında göstərilir, yeni rəqəm yazılana qədər.
  final Failure? failure;

  bool get isExpired => secondsLeft <= 0;

  bool get canSubmit => code.length == AppConstants.otpLength && busy == ContactCodeBusy.none && !confirmed;

  bool get canResend => resendSecondsLeft <= 0 && busy == ContactCodeBusy.none && !confirmed;

  /// [failure] saxlanılmır: hər dəyişiklik onu ya təzələyir, ya da silir. Saniyələr üçün [ticked] var.
  ContactCodeState copyWith({
    int? secondsLeft,
    int? resendSecondsLeft,
    String? code,
    ContactCodeBusy? busy,
    bool? confirmed,
    Failure? failure,
  }) {
    return ContactCodeState(
      channel: channel,
      to: to,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      resendSecondsLeft: resendSecondsLeft ?? this.resendSecondsLeft,
      code: code ?? this.code,
      busy: busy ?? this.busy,
      confirmed: confirmed ?? this.confirmed,
      failure: failure,
    );
  }

  ContactCodeState ticked({required int secondsLeft, required int resendSecondsLeft}) =>
      copyWith(secondsLeft: secondsLeft, resendSecondsLeft: resendSecondsLeft, failure: failure);

  @override
  List<Object?> get props => [channel, to, secondsLeft, resendSecondsLeft, code, busy, confirmed, failure];
}
