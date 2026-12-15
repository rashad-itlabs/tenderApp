part of 'profile_edit_bloc.dart';

final class ProfileEditState extends Equatable {
  const ProfileEditState({
    required this.fullName,
    required this.companyName,
    required this.phone,
    this.showErrors = false,
    this.status = FormStatus.initial,
    this.failure,
  });

  factory ProfileEditState.of(User user) {
    final digits = user.phone.replaceAll(RegExp(r'\D'), '');
    return ProfileEditState(
      fullName: user.fullName,
      companyName: user.companyName,
      // Saytda nömrə müxtəlif yazılışda saxlanıla bilər: +994 (50) 123-45-67, 0501234567.
      phone: digits.length > 9 ? digits.substring(digits.length - 9) : digits,
    );
  }

  final String fullName;
  final String companyName;

  /// +994-dən sonrakı 9 rəqəm.
  final String phone;
  final bool showErrors;
  final FormStatus status;
  final Notice<Failure>? failure;

  FieldError? get fullNameError {
    if (fullName.trim().isEmpty) return FieldError.required;
    if (!Validators.fullName(fullName)) return FieldError.fullName;
    return null;
  }

  FieldError? get companyError => companyName.trim().isEmpty ? FieldError.required : null;

  FieldError? get phoneError {
    if (phone.isEmpty) return FieldError.required;
    if (!Validators.phone(phone)) return FieldError.phone;
    return null;
  }

  bool get isValid => fullNameError == null && companyError == null && phoneError == null;

  ProfileEditState copyWith({
    String? fullName,
    String? companyName,
    String? phone,
    bool? showErrors,
    FormStatus? status,
    Notice<Failure>? failure,
  }) {
    return ProfileEditState(
      fullName: fullName ?? this.fullName,
      companyName: companyName ?? this.companyName,
      phone: phone ?? this.phone,
      showErrors: showErrors ?? this.showErrors,
      status: status ?? this.status,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [fullName, companyName, phone, showErrors, status, failure];
}
