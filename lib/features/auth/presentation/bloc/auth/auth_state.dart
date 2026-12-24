part of 'auth_bloc.dart';

enum AuthStatus {
  unknown,
  authenticated,
  unauthenticated,

  /// Hesab indicə silindi, "Hesabınız bağlandı" ekranı açıqdır.
  closed,
}

final class AuthState extends Equatable {
  const AuthState._({required this.status, this.user, this.closed});

  const AuthState.unknown() : this._(status: AuthStatus.unknown);

  const AuthState.authenticated(User user) : this._(status: AuthStatus.authenticated, user: user);

  const AuthState.unauthenticated() : this._(status: AuthStatus.unauthenticated);

  const AuthState.closed(AccountClosed closed) : this._(status: AuthStatus.closed, closed: closed);

  final AuthStatus status;
  final User? user;

  /// Yalnız [AuthStatus.closed] olanda.
  final AccountClosed? closed;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  @override
  List<Object?> get props => [status, user, closed];
}
