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

  AppException? restoreError;
  final restores = <String>[];

  @override
  Future<AuthResponseModel> restoreAccount(String ticket) async {
    restores.add(ticket);
    if (restoreError case final error?) throw error;
    return const AuthResponseModel(token: 'restored-token', user: _profile, message: 'Hesabınız bərpa olundu.');
  }

  @override
  Future<UserModel> me() async {
    if (meError case final error?) throw error;
    return _profile;
  }

  int logouts = 0;

  @override
  Future<void> logout() async {
    logouts++;
    throw const AppException(FailureCode.network);
  }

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

  group('Hesabın silinməsi', () {
    const pending = AppException(FailureCode.pendingDeletion, 'Mətn', {
      'title': 'Hesabınız silinməyə gözləyir',
      'message': 'Mətn',
      'restore_ticket': 'bilet-7',
    });

    Future<LoginOutcome?> signIn({bool remember = true}) async =>
        (await repo.login(email: 'aysel@example.test', password: 'secret12', remember: remember)).valueOrNull;

    test('telefonda hesabdan heç nə qalmır, serverə heç nə göndərilmir', () async {
      await boot();
      var unregistered = 0;
      repo = AuthRepositoryImpl(service, storage, tokens, beforeLogout: () async => unregistered++);
      await signIn();
      await storage.setStringList('${StorageKeys.readNotifications}7', ['a']);
      await storage.setString(StorageKeys.locale, 'ru');
      final signedOut = expectLater(repo.userChanges, emits(null));
      await repo.forgetAccount();
      await signedOut;
      expect((repo.currentUser, await TokenStore().read(), storage.getString(StorageKeys.user)), (null, null, null));
      expect(storage.getStringList('${StorageKeys.readNotifications}7'), isNull);
      // Telefonun öz ayarları hesabla bağlı deyil.
      expect(storage.getString(StorageKeys.locale), 'ru');
      expect((service.logouts, unregistered), (0, 0));
    });

    test('silinmiş hesaba giriş: serverin mətnləri, bilet diskə yazılmır', () async {
      await boot();
      service.loginError = pending;
      expect(await signIn(), const PendingDeletion(title: 'Hesabınız silinməyə gözləyir', message: 'Mətn'));
      expect((repo.currentUser, await tokens.read()), (null, null));
      final prefs = await SharedPreferences.getInstance();
      expect([for (final key in prefs.getKeys()) '${prefs.get(key)}'].join(), isNot(contains('bilet-7')));
    });

    test('bərpa sessiyanı girişdəki kimi açır', () async {
      await boot();
      service.loginError = pending;
      await signIn();
      expect((await repo.restoreAccount()).valueOrNull, 'Hesabınız bərpa olundu.');
      expect((service.restores.single, repo.currentUser), ('bilet-7', _profile.toEntity()));
      expect(await TokenStore().read(), 'restored-token');
      expect(storage.getString(StorageKeys.user), isNotNull);
    });

    test('"yadda saxla" seçilməyibsə, bərpadan sonra da diskdə heç nə qalmır', () async {
      await boot();
      service.loginError = pending;
      await signIn(remember: false);
      await repo.restoreAccount();
      expect((await tokens.read(), await TokenStore().read()), ('restored-token', null));
      expect(storage.getString(StorageKeys.user), isNull);
    });

    test('bilet bir dəfə işləyir', () async {
      await boot();
      service.loginError = pending;
      await signIn();
      await repo.restoreAccount();
      expect((await repo.restoreAccount()).failureOrNull?.code, FailureCode.rejected);
      expect(service.restores, hasLength(1));
    });

    test('bilet köhnəlibsə, sessiya açılmır', () async {
      await boot();
      service
        ..loginError = pending
        ..restoreError = const AppException(FailureCode.rejected, 'Yenidən daxil olun.');
      await signIn();
      expect((await repo.restoreAccount()).failureOrNull, const Failure(FailureCode.rejected, 'Yenidən daxil olun.'));
      expect(repo.currentUser, isNull);
    });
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
