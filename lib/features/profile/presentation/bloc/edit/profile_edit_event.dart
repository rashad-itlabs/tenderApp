part of 'profile_edit_bloc.dart';

sealed class ProfileEditEvent extends Equatable {
  const ProfileEditEvent();

  @override
  List<Object?> get props => [];
}

final class ProfileEditFullNameChanged extends ProfileEditEvent {
  const ProfileEditFullNameChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class ProfileEditCompanyChanged extends ProfileEditEvent {
  const ProfileEditCompanyChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

/// +994-dən sonrakı 9 rəqəm.
final class ProfileEditPhoneChanged extends ProfileEditEvent {
  const ProfileEditPhoneChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class ProfileEditSubmitted extends ProfileEditEvent {
  const ProfileEditSubmitted();
}
