part of 'login_bloc.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

final class LoginEmailChanged extends LoginEvent {
  const LoginEmailChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class LoginPasswordChanged extends LoginEvent {
  const LoginPasswordChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class LoginRememberToggled extends LoginEvent {
  const LoginRememberToggled();
}

final class LoginSubmitted extends LoginEvent {
  const LoginSubmitted();
}
