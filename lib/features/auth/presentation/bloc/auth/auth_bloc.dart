import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/user.dart';
import '../../../domain/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Tətbiq səviyyəsində sessiya vəziyyəti. Router yönləndirmələri buna əsaslanır.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthState.unknown()) {
    on<_AuthUserChanged>(_onUserChanged);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthAccountDeleted>(_onAccountDeleted);
    on<AuthClosedSeen>((_, emit) => emit(const AuthState.unauthenticated()));
    _subscription = _repository.userChanges.listen((user) => add(_AuthUserChanged(user)));
  }

  final AuthRepository _repository;
  late final StreamSubscription<User?> _subscription;

  void _onUserChanged(_AuthUserChanged event, Emitter<AuthState> emit) {
    final user = event.user;
    // Sessiyanın bağlanması "Hesabınız bağlandı" ekranını əvəz etmir.
    if (user == null && state.status == AuthStatus.closed) return;
    emit(user == null ? const AuthState.unauthenticated() : AuthState.authenticated(user));
  }

  Future<void> _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    final result = await _repository.logout();
    // Server xətası olsa belə lokal sessiyanı bağlayırıq.
    if (!result.isOk) emit(const AuthState.unauthenticated());
  }

  Future<void> _onAccountDeleted(AuthAccountDeleted event, Emitter<AuthState> emit) async {
    emit(AuthState.closed(event.closed));
    await _repository.forgetAccount();
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
