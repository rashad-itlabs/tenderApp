part of 'verification_bloc.dart';

sealed class VerificationEvent extends Equatable {
  const VerificationEvent();

  @override
  List<Object?> get props => [];
}

/// Kodun müddəti və təkrar göndərmə üçün geri sayımı başladır.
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
  const VerificationEmailChecked({this.silent = false});

  /// Tətbiqə qayıdanda avtomatik yoxlama: nəticə yoxdursa, mesaj göstərilmir.
  final bool silent;

  @override
  List<Object?> get props => [silent];
}

/// Hər iki təsdiqdən sonra daxil olmağa cəhd edir.
final class VerificationCompleted extends VerificationEvent {
  const VerificationCompleted();
}
