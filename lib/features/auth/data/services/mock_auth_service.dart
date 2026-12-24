import 'dart:convert';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/json_x.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

/// Mock qaydaları (test üçün):
/// * Giriş: istənilən düzgün e-poçt və şifrə. `wrong@tender.az` — səhv məlumat,
///   `pending@tender.az` — əməkdaş təsdiqi gözlənilir, `deleted@tender.az` — hesab silinib,
///   30 gün ərzində bərpa etmək olar.
/// * VÖEN `0000000000` — tapılmır; qalanları uğurlu.
/// * Qeydiyyat: `taken@tender.az` — artıq mövcuddur.
/// * SMS kodu: `000000` — yanlış; istənilən digər 6 rəqəm qəbul olunur.
class MockAuthService implements AuthService {
  MockAuthService(this._storage);

  final LocalStorage _storage;
  final Map<String, _MockAccount> _accounts = {};

  Future<void> _latency([double f = 1]) => Future<void>.delayed(AppConstants.mockLatency * f);

  static const _demoUser = UserModel(
    id: '1001',
    fullName: 'Əli Məmmədov',
    email: 'eli@sirket.az',
    phone: '+994501234567',
    voen: '1402715001',
    companyName: '“Bakı İnşaat Qrupu” MMC',
    isVerified: true,
  );

  String get _newToken => 'mock-token-${DateTime.now().millisecondsSinceEpoch}';

  static UserModel _demoWith({required String email}) => UserModel(
        id: _demoUser.id,
        fullName: _demoUser.fullName,
        email: email,
        phone: _demoUser.phone,
        voen: _demoUser.voen,
        companyName: _demoUser.companyName,
        isVerified: _demoUser.isVerified,
      );

  @override
  Future<AuthResponseModel> login({required String email, required String password}) async {
    await _latency(1.3);
    final account = _accounts[email.toLowerCase()];
    if (account != null) {
      if (!account.sms || !account.email) {
        throw AppException(FailureCode.verificationRequired, null, {
          'email': account.user.email,
          'masked_phone': Formatters.maskPhone(account.user.phone),
          'sms_verified': account.sms,
          'email_verified': account.email,
          'otp_expires_in_seconds': 300,
          'resend_wait_seconds': 60,
        });
      }
      // Yeni hesab: paket və kateqoriya hələ seçilməyib.
      await _storage.setBool(StorageKeys.mockSeeded, value: true);
      await _storage.remove(StorageKeys.mockSubscription);
      await _storage.setStringList(StorageKeys.mockWatchedCategories, const []);
      await _storage.setStringList(StorageKeys.mockSavedTenders, const []);
      return AuthResponseModel(token: _newToken, user: account.user);
    }
    switch (email.toLowerCase()) {
      case 'wrong@tender.az':
        throw const AppException(FailureCode.invalidCredentials);
      case 'pending@tender.az':
        throw const AppException(FailureCode.pendingApproval);
      case 'deleted@tender.az':
        throw const AppException(FailureCode.pendingDeletion, null, {
          'title': 'Hesabınız silinməyə gözləyir',
          'message': 'Hesabınız silinməyə gözləyir: 23 gün qalıb. «Bərpa et» bassanız, hər şey yerində qalır.',
          'restore_ticket': 'mock-ticket',
        });
    }
    return AuthResponseModel(token: _newToken, user: _demoWith(email: email));
  }

  @override
  Future<AuthResponseModel> restoreAccount(String ticket) async {
    await _latency();
    return AuthResponseModel(token: _newToken, user: _demoUser, message: 'Hesabınız bərpa olundu.');
  }

  @override
  Future<UserModel> me() async {
    await _latency(.4);
    // Mock: "server" istifadəçini saxlanmış profildən tanıyır.
    final raw = _storage.getString(StorageKeys.user);
    if (raw == null) return _demoUser;
    final stored = UserModel.fromJson(jsonDecode(raw) as Json);
    return stored.id == _demoUser.id ? _demoWith(email: stored.email) : stored;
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
  Future<RegistrationTicketModel> register({
    required String fullName,
    required String companyName,
    required String voen,
    required String email,
    required String phone,
    required String password,
  }) async {
    await _latency(1.4);
    if (email.toLowerCase() == 'taken@tender.az') {
      throw const AppException(FailureCode.rejected, 'Bu e-poçt ünvanı ilə artıq qeydiyyat mövcuddur.');
    }
    _accounts[email.toLowerCase()] = _MockAccount(
      UserModel(
        id: '${DateTime.now().millisecondsSinceEpoch}',
        fullName: fullName,
        email: email,
        phone: phone,
        voen: voen,
        companyName: companyName,
        isVerified: true,
      ),
    );
    return RegistrationTicketModel(
      email: email,
      maskedPhone: Formatters.maskPhone(phone),
      otpSeconds: 300,
      resendSeconds: 60,
    );
  }

  _MockAccount _account(String email) {
    final account = _accounts[email.toLowerCase()];
    if (account == null) throw const AppException(FailureCode.notFound);
    return account;
  }

  @override
  Future<void> verifySms(String email, String code, {String? ticket}) async {
    await _latency();
    final account = _account(email);
    if (code == '000000') throw const AppException(FailureCode.otpInvalid);
    account.sms = true;
  }

  @override
  Future<void> resendSms(String email, {String? ticket}) async {
    await _latency(.6);
    _account(email);
  }

  @override
  Future<void> resendEmail(String email, {String? ticket}) async {
    await _latency(.6);
    _account(email);
  }

  @override
  Future<bool> emailVerified(String email, {String? ticket}) async {
    await _latency(.8);
    final account = _account(email)..emailChecks += 1;
    // İstifadəçi linkə keçibmiş kimi: ikinci yoxlamada təsdiqlənir.
    return account.email = account.emailChecks >= 2;
  }

  @override
  Future<void> logout() async {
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

class _MockAccount {
  _MockAccount(this.user);

  final UserModel user;
  bool sms = false;
  bool email = false;
  int emailChecks = 0;
}
