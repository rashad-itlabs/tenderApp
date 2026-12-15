part of 'login_bloc.dart';

final class LoginState extends Equatable {
  const LoginState({
    this.email = '',
    this.password = '',
    this.remember = true,
    this.showErrors = false,
    this.status = FormStatus.initial,
    this.failure,
    this.outcome,
  });

  final String email;
  final String password;
  final bool remember;

  /// İlk göndərişdən sonra sahə xətaları göstərilir.
  final bool showErrors;
  final FormStatus status;
  final Notice<Failure>? failure;
  final Notice<LoginOutcome>? outcome;

  FieldError? get emailError {
    if (email.trim().isEmpty) return FieldError.required;
    if (!Validators.email(email)) return FieldError.email;
    return null;
  }

  FieldError? get passwordError {
    // Uzunluq yalnız qeydiyyatda yoxlanılır: köhnə hesabların şifrəsi qısa ola bilər.
    if (password.isEmpty) return FieldError.required;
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
    Notice<LoginOutcome>? outcome,
  }) {
    return LoginState(
      email: email ?? this.email,
      password: password ?? this.password,
      remember: remember ?? this.remember,
      showErrors: showErrors ?? this.showErrors,
      status: status ?? this.status,
      failure: failure ?? this.failure,
      outcome: outcome ?? this.outcome,
    );
  }

  @override
  List<Object?> get props => [email, password, remember, showErrors, status, failure, outcome];
}
