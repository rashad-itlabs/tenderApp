import 'dart:async';
import 'dart:convert';

import '../../../../core/errors/failure.dart';
import '../../../../core/network/token_store.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._service, this._storage, this._tokens, {Future<void> Function()? beforeLogout})
      : _beforeLogout = beforeLogout {
    _tokens.expired.listen((_) => _closeSession());
  }

  final AuthService _service;
  final LocalStorage _storage;
  final TokenStore _tokens;

  /// Çıxışdan əvvəl, sessiya hələ açıq ikən (push-ların qeydiyyatının silinməsi).
  final Future<void> Function()? _beforeLogout;
  final _controller = StreamController<User?>.broadcast();

  User? _user;
  bool _persist = true;

  /// Təsdiq mərhələsindən sonrakı avtomatik giriş üçün; yalnız yaddaşdadır.
  ({String email, String password, bool remember})? _pending;

  /// Ən yeni `verify_ticket` (qeydiyyatın və ya təsdiqsiz girişin cavabından); yalnız
  /// yaddaşdadır. Tətbiq yenidən açılıbsa, giriş yenisini gətirir.
  String? _verifyTicket;

  /// Silinmiş hesabın bərpa bileti (düzgün şifrə ilə girişin cavabından): bir dəfə işləyir,
  /// 15 dəqiqə keçərlidir. Yalnız yaddaşdadır, ekrana çıxmır.
  ({String ticket, bool remember})? _restoreTicket;

  void _keepTicket(RegistrationTicketModel model) {
    if (model.verifyTicket case final ticket?) _verifyTicket = ticket;
  }

  @override
  Stream<User?> get userChanges => _controller.stream;

  @override
  User? get currentUser => _user;

  Future<void> _openSession(UserModel user, {required bool persist}) async {
    _persist = persist;
    _pending = null;
    _verifyTicket = null;
    _restoreTicket = null;
    if (persist) {
      await _storage.setString(StorageKeys.user, jsonEncode(user.toJson()));
    } else {
      await _storage.remove(StorageKeys.user);
    }
    _user = user.toEntity();
    _controller.add(_user);
  }

  Future<void> _closeSession() async {
    _user = null;
    _pending = null;
    _verifyTicket = null;
    _restoreTicket = null;
    _controller.add(null);
    await _storage.remove(StorageKeys.user);
    await _tokens.clear();
  }

  @override
  Future<Result<User?>> restoreSession() async {
    final result = await guard(_restore);
    // Nə olursa olsun, dinləyicilər sessiyanın vəziyyətini öyrənməlidir.
    if (result.valueOrNull == null) await _closeSession();
    return result;
  }

  Future<User?> _restore() async {
    final raw = _storage.getString(StorageKeys.user);
    // iOS tətbiq silinəndə Keychain-i saxlayır: yenidən qurulmuş tətbiq köhnə
    // tokenlə başlamasın deyə profil yoxdursa, sessiya da yoxdur.
    if (raw == null || await _tokens.read() == null) return null;

    UserModel user;
    try {
      user = await _service.me();
    } on AppException catch (e) {
      if (e.code == FailureCode.unauthorized) return null;
      // Şəbəkə yoxdursa, saxlanmış profillə davam edirik.
      user = UserModel.fromJson(jsonDecode(raw) as Json);
    }
    await _openSession(user, persist: true);
    return _user;
  }

  @override
  Future<Result<LoginOutcome>> login({required String email, required String password, required bool remember}) =>
      guard(() => _login(email: email.trim(), password: password, remember: remember));

  Future<LoginOutcome> _login({required String email, required String password, required bool remember}) async {
    try {
      final response = await _service.login(email: email, password: password);
      await _tokens.save(response.token, persist: remember);
      await _openSession(response.user, persist: remember);
      return LoggedIn(_user!);
    } on AppException catch (e) {
      switch (e.code) {
        case FailureCode.verificationRequired:
          final model = RegistrationTicketModel.fromLogin(e.data ?? const {}, email: email);
          _keepTicket(model);
          final ticket = model.toEntity();
          _pending = (email: ticket.email, password: password, remember: remember);
          return NeedsVerification(ticket);
        case FailureCode.pendingApproval:
          _pending = null;
          return const AwaitingApproval();
        case FailureCode.pendingDeletion:
          _pending = null;
          final data = e.data ?? const {};
          _restoreTicket = (ticket: data.text('restore_ticket') ?? '', remember: remember);
          return PendingDeletion(title: data.text('title') ?? '', message: data.text('message') ?? '');
        default:
          rethrow;
      }
    }
  }

  @override
  Future<Result<CompanyInfo>> lookupVoen(String voen) => guard(() async => (await _service.lookupVoen(voen)).toEntity());

  @override
  Future<Result<RegistrationTicket>> register(RegisterParams p) => guard(() async {
        final model = await _service.register(
          fullName: p.fullName.trim(),
          companyName: p.companyName,
          voen: p.voen,
          email: p.email.trim(),
          phone: p.phone,
          password: p.password,
        );
        _keepTicket(model);
        final ticket = model.toEntity();
        _pending = (email: ticket.email, password: p.password, remember: true);
        return ticket;
      });

  @override
  Future<Result<void>> verifySms(String email, String code) =>
      guard(() => _service.verifySms(email, code, ticket: _verifyTicket));

  @override
  Future<Result<void>> resendSms(String email) => guard(() => _service.resendSms(email, ticket: _verifyTicket));

  @override
  Future<Result<void>> resendEmail(String email) => guard(() => _service.resendEmail(email, ticket: _verifyTicket));

  @override
  Future<Result<bool>> checkEmailVerified(String email) =>
      guard(() => _service.emailVerified(email, ticket: _verifyTicket));

  @override
  Future<Result<LoginOutcome?>> completeRegistration(String email) => guard(() async {
        final pending = _pending;
        if (pending == null || pending.email != email) return null;
        return _login(email: pending.email, password: pending.password, remember: pending.remember);
      });

  @override
  Future<void> updateUser(User user) => _openSession(
        UserModel(
          id: user.id,
          fullName: user.fullName,
          email: user.email,
          phone: user.phone,
          voen: user.voen,
          companyName: user.companyName,
          isVerified: user.isVerified,
        ),
        persist: _persist,
      );

  @override
  Future<Result<void>> logout() => guard(() async {
        try {
          await _beforeLogout?.call();
        } on Object {
          // Çıxışı dayandırmır.
        }
        try {
          await _service.logout();
        } on AppException {
          // Server cavab verməsə belə bu cihazda sessiya bağlanır.
        } finally {
          await _closeSession();
        }
      });

  @override
  Future<Result<String?>> restoreAccount() => guard(() async {
        final restore = _restoreTicket;
        if (restore == null) throw const AppException(FailureCode.rejected);
        final response = await _service.restoreAccount(restore.ticket);
        await _tokens.save(response.token, persist: restore.remember);
        await _openSession(response.user, persist: restore.remember);
        return response.message;
      });

  /// Token artıq keçərsizdir: çıxış sorğusu və push-ların qeydiyyatının silinməsi göndərilmir.
  @override
  Future<void> forgetAccount() async {
    final id = _user?.id;
    await _closeSession();
    if (id != null) await _storage.remove('${StorageKeys.readNotifications}$id');
  }
}
