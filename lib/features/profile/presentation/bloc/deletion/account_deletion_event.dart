part of 'account_deletion_bloc.dart';

sealed class AccountDeletionEvent extends Equatable {
  const AccountDeletionEvent();

  @override
  List<Object?> get props => [];
}

/// Birinci ekranın məlumatı: ilk yükləmə və təkrar cəhd.
final class AccountDeletionStarted extends AccountDeletionEvent {
  const AccountDeletionStarted();
}

/// "Davam et": şifrə addımı.
final class AccountDeletionContinued extends AccountDeletionEvent {
  const AccountDeletionContinued();
}

/// Şifrə addımından siyahılara qayıdış.
final class AccountDeletionBack extends AccountDeletionEvent {
  const AccountDeletionBack();
}

final class AccountDeletionPasswordChanged extends AccountDeletionEvent {
  const AccountDeletionPasswordChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class AccountDeletionSubmitted extends AccountDeletionEvent {
  const AccountDeletionSubmitted();
}

final class _AccountDeletionTicked extends AccountDeletionEvent {
  const _AccountDeletionTicked();
}
