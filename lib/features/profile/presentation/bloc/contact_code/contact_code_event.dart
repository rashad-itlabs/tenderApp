part of 'contact_code_bloc.dart';

sealed class ContactCodeEvent extends Equatable {
  const ContactCodeEvent();

  @override
  List<Object?> get props => [];
}

/// Kodun müddəti və təkrar göndərmə üçün geri sayımı başladır.
final class ContactCodeStarted extends ContactCodeEvent {
  const ContactCodeStarted();
}

final class _ContactCodeTicked extends ContactCodeEvent {
  const _ContactCodeTicked();
}

final class ContactCodeChanged extends ContactCodeEvent {
  const ContactCodeChanged(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

final class ContactCodeSubmitted extends ContactCodeEvent {
  const ContactCodeSubmitted();
}

final class ContactCodeResent extends ContactCodeEvent {
  const ContactCodeResent();
}
