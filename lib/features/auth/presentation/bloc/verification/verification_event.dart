part of 'verification_bloc.dart';

sealed class VerificationEvent extends Equatable {
  const VerificationEvent();

  @override
  List<Object?> get props => [];
}

/// OTP geri sayımını başladır.
final class VerificationStarted extends VerificationEvent {
  const VerificationStarted();
}

final class _VerificationTicked extends VerificationEvent {
  const _VerificationTicked();
}

final class VerificationCodeChanged extends VerificationEvent {
  const VerificationCodeChanged(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

final class VerificationSmsSubmitted extends VerificationEvent {
  const VerificationSmsSubmitted();
}

final class VerificationSmsResent extends VerificationEvent {
  const VerificationSmsResent();
}

final class VerificationEmailResent extends VerificationEvent {
  const VerificationEmailResent();
}

final class VerificationEmailChecked extends VerificationEvent {
  const VerificationEmailChecked();
}

/// Hər iki təsdiqdən sonra sessiyanı açır.
final class VerificationCompleted extends VerificationEvent {
  const VerificationCompleted();
}
