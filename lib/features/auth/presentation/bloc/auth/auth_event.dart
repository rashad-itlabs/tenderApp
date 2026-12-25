part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Repository-dən gələn sessiya dəyişikliyi (daxili).
final class _AuthUserChanged extends AuthEvent {
  const _AuthUserChanged(this.user);

  final User? user;

  @override
  List<Object?> get props => [user];
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Server hesabı bağladı: bu telefonda sessiya və profil silinir.
final class AuthAccountDeleted extends AuthEvent {
  const AuthAccountDeleted(this.closed);

  final AccountClosed closed;

  @override
  List<Object?> get props => [closed];
}

/// "Hesabınız bağlandı" ekranı bağlandı: giriş ekranı açılır.
final class AuthClosedSeen extends AuthEvent {
  const AuthClosedSeen();
}
