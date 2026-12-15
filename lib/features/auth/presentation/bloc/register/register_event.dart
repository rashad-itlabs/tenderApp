part of 'register_bloc.dart';

sealed class RegisterEvent extends Equatable {
  const RegisterEvent();

  @override
  List<Object?> get props => [];
}

final class RegisterFullNameChanged extends RegisterEvent {
  const RegisterFullNameChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class RegisterVoenChanged extends RegisterEvent {
  const RegisterVoenChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

/// VÖEN-in vergi bazasında yoxlanılması (10 rəqəm daxil edildikdə avtomatik).
final class RegisterVoenCheckRequested extends RegisterEvent {
  const RegisterVoenCheckRequested();
}

final class RegisterEmailChanged extends RegisterEvent {
  const RegisterEmailChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

/// +994-dən sonrakı 9 rəqəm.
final class RegisterPhoneChanged extends RegisterEvent {
  const RegisterPhoneChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class RegisterPasswordChanged extends RegisterEvent {
  const RegisterPasswordChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class RegisterSubmitted extends RegisterEvent {
  const RegisterSubmitted();
}
