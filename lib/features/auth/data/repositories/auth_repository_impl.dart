import 'dart:async';
import 'dart:convert';

import '../../../../core/errors/failure.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/local_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._service, this._storage);

  final AuthService _service;
  final LocalStorage _storage;
  final _controller = StreamController<User?>.broadcast();

  String? _token;
  User? _user;

  @override
  Stream<User?> get userChanges => _controller.stream;

  @override
  User? get currentUser => _user;

  void _setSession(AuthResponseModel? session, {bool persist = true}) {
    _token = session?.token;
    _user = session?.user.toEntity();
    if (session == null) {
      _storage.remove(StorageKeys.session);
    } else if (persist) {
      _storage.setString(StorageKeys.session, jsonEncode(session.toJson()));
    }
    _controller.add(_user);
  }

  @override
  Future<Result<User?>> restoreSession() async {
    final result = await _restore();
    // Nə olursa olsun, dinləyicilər sessiyanın vəziyyətini öyrənməlidir.
    if (!result.isOk) _setSession(null);
    return result;
  }

  Future<Result<User?>> _restore() => guard(() async {
        final raw = _storage.getString(StorageKeys.session);
        if (raw == null) {
          _setSession(null);
          return null;
        }
        final saved = AuthResponseModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
        try {
          // Token hələ də keçərlidirmi? (`GET /auth/me`)
          final user = await _service.me(saved.token);
          _setSession(AuthResponseModel(token: saved.token, user: user));
        } on AppException catch (e) {
          if (e.code == FailureCode.unauthorized) {
            _setSession(null);
            return null;
          }
          // Şəbəkə yoxdursa, saxlanmış sessiya ilə davam edirik.
          _setSession(saved);
        }
        return _user;
      });

  @override
  Future<Result<User>> login({required String email, required String password, required bool remember}) => guard(() async {
        final res = await _service.login(email: email.trim(), password: password);
        _setSession(res, persist: remember);
        return _user!;
      });

  @override
  Future<Result<CompanyInfo>> lookupVoen(String voen) => guard(() async => (await _service.lookupVoen(voen)).toEntity());

  @override
  Future<Result<RegistrationTicket>> register(RegisterParams p) => guard(() async {
        final ticket = await _service.register({
          'full_name': p.fullName.trim(),
          'voen': p.voen,
          'company_name': p.companyName,
          'email': p.email.trim(),
          'email_address': p.email.trim(),
          'phone': p.phone,
          'password': p.password,
        });
        return ticket.toEntity();
      });

  @override
  Future<Result<void>> verifySms(String ticketId, String code) => guard(() => _service.verifySms(ticketId, code));

  @override
  Future<Result<void>> resendSms(String ticketId) => guard(() => _service.resendSms(ticketId));

  @override
  Future<Result<void>> resendEmail(String ticketId) => guard(() => _service.resendEmail(ticketId));

  @override
  Future<Result<bool>> checkEmailVerified(String ticketId) => guard(() => _service.emailVerified(ticketId));

  @override
  Future<Result<User>> completeRegistration(String ticketId) => guard(() async {
        final res = await _service.completeRegistration(ticketId);
        _setSession(res);
        return _user!;
      });

  @override
  Future<Result<void>> logout() => guard(() async {
        final token = _token;
        if (token != null) await _service.logout(token);
        _setSession(null);
      });
}
