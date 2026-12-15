import 'dart:convert';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/storage/local_storage.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

/// Mock qaydaları (test üçün):
/// * Giriş: istənilən düzgün e-poçt + ən azı 6 simvollu şifrə. `wrong@tender.az` — səhv məlumat.
/// * VÖEN `0000000000` — tapılmır; qalanları uğurlu.
/// * Qeydiyyat: `taken@tender.az` — artıq mövcuddur.
/// * SMS kodu: `000000` — yanlış; istənilən digər 6 rəqəm qəbul olunur.
class MockAuthService implements AuthService {
  MockAuthService(this._storage);

  final LocalStorage _storage;
  final Map<String, Map<String, dynamic>> _tickets = {};

  Future<void> _latency([double f = 1]) => Future<void>.delayed(AppConstants.mockLatency * f);

  static const _demoUser = UserModel(
    id: 'u_1001',
    fullName: 'Rashad Aliyev',
    email: 'eli@sirket.az',
    phone: '+994501234567',
    voen: '1402715001',
    companyName: '“Bakı İnşaat Qrupu” MMC',
    isVerified: true,
  );

  @override
  Future<AuthResponseModel> login({required String email, required String password}) async {
    await _latency(1.3);
    if (email.toLowerCase() == 'wrong@tender.az') {
      throw const AppException(FailureCode.invalidCredentials);
    }
    final user = UserModel(
      id: _demoUser.id,
      fullName: _demoUser.fullName,
      email: email,
      phone: _demoUser.phone,
      voen: _demoUser.voen,
      companyName: _demoUser.companyName,
      isVerified: true,
    );
    return AuthResponseModel(token: 'mock-token-${DateTime.now().millisecondsSinceEpoch}', user: user);
  }

  @override
  Future<UserModel> me(String token) async {
    await _latency(.4);
    if (!token.startsWith('mock-token')) throw const AppException(FailureCode.unauthorized);
    // Mock: "server" istifadəçini saxlanmış sessiyadan tanıyır.
    final raw = _storage.getString(StorageKeys.session);
    if (raw == null) return _demoUser;
    final stored = AuthResponseModel.fromJson(jsonDecode(raw) as Map<String, dynamic>).user;
    // Demo hesabın profili "serverdə" saxlanır: köhnə sessiyada nə yazılıbsa yazılsın,
    // ad, telefon və şirkət həmişə aktual məlumatla qayıdır (e-poçt girişdəki kimi qalır).
    if (stored.id == _demoUser.id) {
      return UserModel(
        id: _demoUser.id,
        fullName: _demoUser.fullName,
        email: stored.email,
        phone: _demoUser.phone,
        voen: _demoUser.voen,
        companyName: _demoUser.companyName,
        isVerified: _demoUser.isVerified,
      );
    }
    return stored;
  }

  @override
  Future<CompanyInfoModel> lookupVoen(String voen) async {
    await _latency(1.2);
    if (voen == '0000000000') throw const AppException(FailureCode.voenNotFound);
    const known = {
      '1402715001': '“Bakı İnşaat Qrupu” MMC',
      '1700038881': '“Rəqəmsal Həllər” MMC',
    };
    return CompanyInfoModel(voen: voen, name: known[voen] ?? '“Tender Partnyor $voen” MMC');
  }

  @override
  Future<RegistrationTicketModel> register(Map<String, dynamic> body) async {
    await _latency(1.4);
    final email = (body['email'] as String).toLowerCase();
    if (email == 'taken@tender.az') throw const AppException(FailureCode.emailTaken);
    final id = 'reg_${DateTime.now().millisecondsSinceEpoch}';
    _tickets[id] = {...body, 'sms': false, 'email': false, 'email_checks': 0};
    return RegistrationTicketModel(id: id, email: body['email'] as String, phone: body['phone'] as String);
  }

  Map<String, dynamic> _ticket(String id) {
    final t = _tickets[id];
    if (t == null) throw const AppException(FailureCode.notFound);
    return t;
  }

  @override
  Future<void> verifySms(String ticketId, String code) async {
    await _latency();
    final t = _ticket(ticketId);
    if (code == '000000') throw const AppException(FailureCode.otpInvalid);
    t['sms'] = true;
  }

  @override
  Future<void> resendSms(String ticketId) async {
    await _latency(.6);
    _ticket(ticketId);
  }

  @override
  Future<void> resendEmail(String ticketId) async {
    await _latency(.6);
    _ticket(ticketId);
  }

  @override
  Future<bool> emailVerified(String ticketId) async {
    await _latency(.8);
    final t = _ticket(ticketId);
    // İstifadəçi linkə keçibmiş kimi: ikinci yoxlamada təsdiqlənir.
    t['email_checks'] = (t['email_checks'] as int) + 1;
    if ((t['email_checks'] as int) >= 2) t['email'] = true;
    return t['email'] as bool;
  }

  @override
  Future<AuthResponseModel> completeRegistration(String ticketId) async {
    await _latency(.8);
    final t = _ticket(ticketId);
    if (t['sms'] != true || t['email'] != true) throw const AppException(FailureCode.unauthorized);
    // Yeni hesab: paket və kateqoriya hələ seçilməyib.
    await _storage.setBool(StorageKeys.mockSeeded, value: true);
    await _storage.remove(StorageKeys.mockSubscription);
    await _storage.setStringList(StorageKeys.mockWatchedCategories, const []);
    await _storage.setStringList(StorageKeys.mockSavedTenders, const []);
    _tickets.remove(ticketId);
    return AuthResponseModel(
      token: 'mock-token-${DateTime.now().millisecondsSinceEpoch}',
      user: UserModel(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        fullName: t['full_name'] as String,
        email: t['email_address'] as String,
        phone: t['phone'] as String,
        voen: t['voen'] as String,
        companyName: t['company_name'] as String,
        isVerified: true,
      ),
    );
  }

  @override
  Future<void> logout(String token) async {
    await _latency(.4);
    // Demo hesab növbəti girişdə yenidən hazır vəziyyətdə olsun.
    for (final key in [
      StorageKeys.mockSeeded,
      StorageKeys.mockSubscription,
      StorageKeys.mockWatchedCategories,
      StorageKeys.mockSavedTenders,
    ]) {
      await _storage.remove(key);
    }
  }
}
