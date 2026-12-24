import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/network/token_store.dart';
import 'package:tender/core/storage/local_storage.dart';
import 'package:tender/features/auth/data/models/user_model.dart';
import 'package:tender/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:tender/features/auth/data/services/mock_auth_service.dart';
import 'package:tender/features/auth/domain/entities/user.dart';

const _profile = UserModel(
  id: '7',
  fullName: 'Aysel Quliyeva',
  email: 'aysel@example.test',
  phone: '+994501234567',
  voen: '1402715001',
  companyName: 'Test MMC',
  isVerified: true,
);

class _StubAuthService extends MockAuthService {
  _StubAuthService(super.storage);

  AppException? loginError;
  AppException? meError;
  final logins = <String>[];

  @override
  Future<AuthResponseModel> login({required String email, required String password}) async {
    logins.add('$email/$password');
    if (loginError case final error?) throw error;
    return const AuthResponseModel(token: 'server-token', user: _profile);
  }

  @override
  Future<UserModel> me() async {
    if (meError case final error?) throw error;
    return _profile;
  }

  @override
  Future<void> logout() async => throw const AppException(FailureCode.network);

  /// Təsdiq sorğularının apardığı bilet: `sorğu/bilet`.
  final tickets = <String>[];

  @override
  Future<RegistrationTicketModel> register({
    required String fullName,
    required String companyName,
    required String voen,
    required String email,
    required String phone,
    required String password,
  }) async =>
      RegistrationTicketModel(email: email, maskedPhone: '+994 (50) ***-**-67', verifyTicket: 'bilet-1');

  @override
  Future<void> verifySms(String email, String code, {String? ticket}) async => tickets.add('sms/$ticket');

  @override
  Future<void> resendSms(String email, {String? ticket}) async => tickets.add('kod/$ticket');

  @override
  Future<void> resendEmail(String email, {String? ticket}) async => tickets.add('məktub/$ticket');

  @override
  Future<bool> emailVerified(String email, {String? ticket}) async {
    tickets.add('status/$ticket');
    return false;
  }
}

void main() {
  late LocalStorage storage;
  late TokenStore tokens;
  late _StubAuthService service;
  late AuthRepositoryImpl repo;

  Future<void> boot({bool profile = false, bool token = false}) async {
    SharedPreferences.setMockInitialValues({if (profile) StorageKeys.user: jsonEncode(_profile.toJson())});
    FlutterSecureStorage.setMockInitialValues({if (token) TokenStore.key: 'stored-token'});
    storage = LocalStorage(await SharedPreferences.getInstance());
    tokens = TokenStore();
    service = _StubAuthService(storage);
    repo = AuthRepositoryImpl(service, storage, tokens);
  }

  test('giriş tokeni və profili saxlayır', () async {
    await boot();
    final result = await repo.login(email: ' aysel@example.test ', password: 'secret12', remember: true);
    expect(result.valueOrNull, LoggedIn(_profile.toEntity()));
    expect(service.logins, ['aysel@example.test/secret12']);
    expect(await TokenStore().read(), 'server-token');
    expect(storage.getString(StorageKeys.user), isNot(contains('token')));
  });

  test('"yadda saxla" seçilməyibsə, diskdə heç nə qalmır', () async {
    await boot();
    await repo.login(email: 'aysel@example.test', password: 'secret12', remember: false);
    expect(await tokens.read(), 'server-token');
    expect(await TokenStore().read(), isNull);
    expect(storage.getString(StorageKeys.user), isNull);
  });

  test('şəbəkə yoxdursa, saxlanmış profil ilə davam edir', () async {
    await boot(profile: true, token: true);
    service.meError = const AppException(FailureCode.network);
    expect((await repo.restoreSession()).valueOrNull, _profile.toEntity());
  });

  test('server tokeni qəbul etmirsə, sessiya silinir', () async {
    await boot(profile: true, token: true);
    service.meError = const AppException(FailureCode.unauthorized);
    expect((await repo.restoreSession()).valueOrNull, isNull);
    expect(storage.getString(StorageKeys.user), isNull);
    expect(await TokenStore().read(), isNull);
  });

  test('profilsiz qalan token (iOS-da yenidən quraşdırma) istifadə olunmur', () async {
    await boot(token: true);
    expect((await repo.restoreSession()).valueOrNull, isNull);
    expect(await TokenStore().read(), isNull);
  });

  test('iş zamanı vaxtı bitən token istifadəçini çıxarır', () async {
    await boot();
    await repo.login(email: 'aysel@example.test', password: 'secret12', remember: true);
    final signedOut = expectLater(repo.userChanges, emits(null));
    await tokens.expire('server-token');
    await signedOut;
    expect(repo.currentUser, isNull);
  });

  test('server cavab verməsə belə çıxış bu cihazda sessiyanı bağlayır', () async {
    await boot();
    await repo.login(email: 'aysel@example.test', password: 'secret12', remember: true);
    expect((await repo.logout()).isOk, isTrue);
    expect(await TokenStore().read(), isNull);
    expect(repo.currentUser, isNull);
  });

  test('çıxışda push-ların qeydiyyatı sessiya hələ açıq ikən silinir; xətası çıxışı dayandırmır', () async {
    await boot();
    final seen = <String?>[];
    repo = AuthRepositoryImpl(service, storage, tokens, beforeLogout: () async {
      seen.add(await tokens.read());
      throw StateError('şəbəkə');
    });
    await repo.login(email: 'aysel@example.test', password: 'secret12', remember: true);
    expect((await repo.logout()).isOk, isTrue);
    expect(seen, ['server-token']);
    expect(repo.currentUser, isNull);
  });

  test('təsdiqsiz hesab: bilet qaytarılır, təsdiqdən sonra giriş təkrarlanır', () async {
    await boot();
    service.loginError = const AppException(FailureCode.verificationRequired, null, {
      'email': 'aysel@example.test',
      'masked_phone': '+994 (50) ***-**-67',
      'sms_verified': true,
      'email_verified': false,
    });
    final outcome = (await repo.login(email: 'aysel@example.test', password: 'secret12', remember: true)).valueOrNull;
    expect(outcome, isA<NeedsVerification>().having((o) => o.ticket.smsVerified, 'smsVerified', isTrue));

    service.loginError = null;
    expect((await repo.completeRegistration('aysel@example.test')).valueOrNull, isA<LoggedIn>());
    // Şifrə istifadə olunandan sonra yaddaşdan silinir.
    expect((await repo.completeRegistration('aysel@example.test')).valueOrNull, isNull);
  });

  group('Təsdiq bileti (X-Verify-Ticket)', () {
    const params = RegisterParams(
      fullName: 'Aysel Quliyeva',
      voen: '1402715001',
      companyName: 'Test MMC',
      email: 'aysel@example.test',
      phone: '+994501234567',
      password: 'secret12',
    );

    Future<void> verifyAll() async {
      await repo.resendSms('aysel@example.test');
      await repo.verifySms('aysel@example.test', '123456');
      await repo.resendEmail('aysel@example.test');
      await repo.checkEmailVerified('aysel@example.test');
    }

    test('qeydiyyatın bileti hər təsdiq sorğusuna verilir', () async {
      await boot();
      await repo.register(params);
      await verifyAll();
      expect(service.tickets, ['kod/bilet-1', 'sms/bilet-1', 'məktub/bilet-1', 'status/bilet-1']);
    });

    test('ən yeni bilet: təsdiqsiz girişin bileti', () async {
      await boot();
      await repo.register(params);
      service.loginError = const AppException(FailureCode.verificationRequired, null, {
        'email': 'aysel@example.test',
        'verify_ticket': 'bilet-2',
      });
      await repo.login(email: 'aysel@example.test', password: 'secret12', remember: true);
      await verifyAll();
      expect(service.tickets, ['kod/bilet-2', 'sms/bilet-2', 'məktub/bilet-2', 'status/bilet-2']);
    });

    test('bileti olmayan 403 əvvəlki bileti silmir', () async {
      await boot();
      await repo.register(params);
      service.loginError = const AppException(FailureCode.verificationRequired, null, {'email': 'aysel@example.test'});
      await repo.login(email: 'aysel@example.test', password: 'secret12', remember: true);
      await repo.resendSms('aysel@example.test');
      expect(service.tickets, ['kod/bilet-1']);
    });

    test('giriş və çıxışdan sonra bilet qalmır', () async {
      await boot();
      await repo.register(params);
      expect((await repo.completeRegistration('aysel@example.test')).valueOrNull, isA<LoggedIn>());
      await repo.resendSms('aysel@example.test');
      await repo.register(params);
      await repo.logout();
      await repo.resendEmail('aysel@example.test');
      expect(service.tickets, ['kod/null', 'məktub/null']);
    });
  });
}
