part of 'login_bloc.dart';

final class LoginState extends Equatable {
  const LoginState({
    this.email = '',
    this.password = '',
    this.remember = true,
    this.showErrors = false,
    this.status = FormStatus.initial,
    this.failure,
  });

  final String email;
  final String password;
  final bool remember;

  /// İlk göndərişdən sonra sahə xətaları göstərilir.
  final bool showErrors;
  final FormStatus status;
  final Notice<Failure>? failure;

  FieldError? get emailError {
    if (email.trim().isEmpty) return FieldError.required;
    if (!Validators.email(email)) return FieldError.email;
    return null;
  }

  FieldError? get passwordError {
    if (password.isEmpty) return FieldError.required;
    if (!Validators.password(password)) return FieldError.passwordShort;
    return null;
  }

  bool get isValid => emailError == null && passwordError == null;

  LoginState copyWith({
    String? email,
    String? password,
    bool? remember,
    bool? showErrors,
    FormStatus? status,
    Notice<Failure>? failure,
  }) {
    return LoginState(
      email: email ?? this.email,
      password: password ?? this.password,
      remember: remember ?? this.remember,
      showErrors: showErrors ?? this.showErrors,
      status: status ?? this.status,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [email, password, remember, showErrors, status, failure];
}
