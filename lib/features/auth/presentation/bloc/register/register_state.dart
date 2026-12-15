part of 'register_bloc.dart';

enum VoenStatus { initial, checking, verified, notFound, failure }

final class RegisterState extends Equatable {
  const RegisterState({
    this.fullName = '',
    this.voen = '',
    this.voenStatus = VoenStatus.initial,
    this.companyName = '',
    this.email = '',
    this.phone = '',
    this.password = '',
    this.showErrors = false,
    this.status = FormStatus.initial,
    this.failure,
    this.ticket,
  });

  final String fullName;
  final String voen;
  final VoenStatus voenStatus;

  /// VÖEN yoxlandıqdan sonra vergi bazasından gəlir.
  final String companyName;
  final String email;

  /// +994-dən sonrakı 9 rəqəm.
  final String phone;
  final String password;
  final bool showErrors;
  final FormStatus status;
  final Notice<Failure>? failure;

  /// Uğurlu qeydiyyatdan sonra təsdiq ekranına ötürülür.
  final RegistrationTicket? ticket;

  FieldError? get fullNameError {
    if (fullName.trim().isEmpty) return FieldError.required;
    if (!Validators.fullName(fullName)) return FieldError.fullName;
    return null;
  }

  FieldError? get voenError {
    if (voen.isEmpty) return FieldError.required;
    if (!Validators.voen(voen)) return FieldError.voen;
    if (voenStatus == VoenStatus.notFound) return FieldError.voenNotFound;
    if (voenStatus != VoenStatus.verified) return FieldError.voenNotChecked;
    return null;
  }

  FieldError? get emailError {
    if (email.trim().isEmpty) return FieldError.required;
    if (!Validators.email(email)) return FieldError.email;
    return null;
  }

  FieldError? get phoneError {
    if (phone.isEmpty) return FieldError.required;
    if (!Validators.phone(phone)) return FieldError.phone;
    return null;
  }

  FieldError? get passwordError {
    if (password.isEmpty) return FieldError.required;
    if (!Validators.password(password)) return FieldError.passwordShort;
    return null;
  }

  int get passwordStrength => Validators.passwordStrength(password);

  bool get isValid =>
      fullNameError == null && voenError == null && emailError == null && phoneError == null && passwordError == null;

  RegisterState copyWith({
    String? fullName,
    String? voen,
    VoenStatus? voenStatus,
    String? companyName,
    String? email,
    String? phone,
    String? password,
    bool? showErrors,
    FormStatus? status,
    Notice<Failure>? failure,
    RegistrationTicket? ticket,
  }) {
    return RegisterState(
      fullName: fullName ?? this.fullName,
      voen: voen ?? this.voen,
      voenStatus: voenStatus ?? this.voenStatus,
      companyName: companyName ?? this.companyName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      showErrors: showErrors ?? this.showErrors,
      status: status ?? this.status,
      failure: failure ?? this.failure,
      ticket: ticket ?? this.ticket,
    );
  }

  @override
  List<Object?> get props =>
      [fullName, voen, voenStatus, companyName, email, phone, password, showErrors, status, failure, ticket];
}
