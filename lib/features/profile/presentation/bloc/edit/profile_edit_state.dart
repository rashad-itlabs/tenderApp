part of 'profile_edit_bloc.dart';

final class ProfileEditState extends Equatable {
  const ProfileEditState({
    required this.fullName,
    required this.companyName,
    required this.phone,
    required this.savedPhone,
    required this.email,
    required this.savedEmail,
    this.showErrors = false,
    this.status = FormStatus.initial,
    this.codeSent,
    this.failure,
  });

  factory ProfileEditState.of(User user) {
    final phone = localDigits(user.phone);
    return ProfileEditState(
      fullName: user.fullName,
      companyName: user.companyName,
      phone: phone,
      savedPhone: phone,
      email: user.email,
      savedEmail: user.email,
    );
  }

  /// Saytda nömrə müxtəlif yazılışda saxlanıla bilər: +994 (50) 123-45-67, 0501234567.
  static String localDigits(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length > 9 ? digits.substring(digits.length - 9) : digits;
  }

  final String fullName;
  final String companyName;

  /// +994-dən sonrakı 9 rəqəm.
  final String phone;

  /// Hesabın nömrəsi, eyni formatda.
  final String savedPhone;
  final String email;

  /// Hesabın ünvanı.
  final String savedEmail;
  final bool showErrors;
  final FormStatus status;

  /// Yeni nömrəyə və ya ünvana kod gedib: pəncərə açılmalıdır.
  final Notice<ContactCode>? codeSent;
  final Notice<Failure>? failure;

  FieldError? get fullNameError {
    if (fullName.trim().isEmpty) return FieldError.required;
    if (!Validators.fullName(fullName)) return FieldError.fullName;
    return null;
  }

  FieldError? get companyError => companyName.trim().isEmpty ? FieldError.required : null;

  FieldError? get phoneError {
    if (phone.isEmpty) return FieldError.required;
    if (!phoneChanged) return null;
    if (!Validators.phone(phone)) return FieldError.phone;
    return null;
  }

  bool get phoneChanged => phone != savedPhone;

  /// Server ünvanı kiçik hərflərlə, boşluqsuz saxlayır və müqayisə edir.
  String get typedEmail => email.trim().toLowerCase();

  FieldError? get emailError {
    if (email.trim().isEmpty) return FieldError.required;
    if (!emailChanged) return null;
    if (!Validators.email(email)) return FieldError.email;
    return null;
  }

  bool get emailChanged => typedEmail != savedEmail.trim().toLowerCase();

  bool get isValid => fullNameError == null && companyError == null && phoneError == null && emailError == null;

  ProfileEditState copyWith({
    String? fullName,
    String? companyName,
    String? phone,
    String? savedPhone,
    String? email,
    String? savedEmail,
    bool? showErrors,
    FormStatus? status,
    Notice<ContactCode>? codeSent,
    Notice<Failure>? failure,
  }) {
    return ProfileEditState(
      fullName: fullName ?? this.fullName,
      companyName: companyName ?? this.companyName,
      phone: phone ?? this.phone,
      savedPhone: savedPhone ?? this.savedPhone,
      email: email ?? this.email,
      savedEmail: savedEmail ?? this.savedEmail,
      showErrors: showErrors ?? this.showErrors,
      status: status ?? this.status,
      codeSent: codeSent ?? this.codeSent,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [fullName, companyName, phone, savedPhone, email, savedEmail, showErrors, status, codeSent, failure];
}
