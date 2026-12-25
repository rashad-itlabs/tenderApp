import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tender/core/network/api_client.dart';
import 'package:tender/core/network/auth_interceptor.dart';
import 'package:tender/core/network/token_store.dart';
import 'package:tender/core/storage/local_storage.dart';
import 'package:tender/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:tender/features/auth/data/services/remote_auth_service.dart';
import 'package:tender/features/auth/domain/entities/user.dart';

/// Uydurma server: qeydiyyat və girişin cavabında `verify_ticket` verir.
class _Server implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  /// Girişin cavabı: `null` — uğurlu giriş, əks halda 403 `requires_verification`.
  String? loginTicket = 'bilet-giris';

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? stream, Future<void>? cancel) async {
    requests.add(options);
    final (status, body) = switch (options.path) {
      '/api/auth/register' => (200, <String, Object?>{
          'success': true,
          'email': 'aysel@example.test',
          'masked_phone': '+994 (50) ***-**-67',
          'sms_sent': true,
          'otp_ttl_seconds': 300,
          'resend_cooldown_seconds': 60,
          'verify_ticket': 'bilet-qeydiyyat',
        }),
      '/api/auth/mobile/login' when loginTicket != null => (403, <String, Object?>{
          'success': false,
          'requires_verification': true,
          'verify_ticket': loginTicket,
          'email': 'aysel@example.test',
          'email_verified': false,
          'sms_verified': true,
        }),
      '/api/auth/mobile/login' => (200, <String, Object?>{
          'ok': true,
          'token': 'server-token',
          'user': {'id': 7, 'full_name': 'Aysel Quliyeva', 'email': 'aysel@example.test', 'is_verified': 1},
        }),
      '/api/auth/verification-status' => (200, <String, Object?>{'email_verified': true}),
      _ => (200, <String, Object?>{'success': true}),
    };
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}

  /// Son sorğunun `X-Verify-Ticket` başlığı.
  String? ticketOf(String path) =>
      requests.lastWhere((r) => r.path == path).headers[RemoteAuthService.ticketHeader] as String?;
}

void main() {
  late _Server server;
  late AuthRepositoryImpl repo;

  const params = RegisterParams(
    fullName: 'Aysel Quliyeva',
    voen: '1402715001',
    companyName: 'Test MMC',
    email: 'aysel@example.test',
    phone: '+994501234567',
    password: 'secret12',
  );
  const email = 'aysel@example.test';

  Future<void> verifyAll() async {
    await repo.resendSms(email);
    await repo.verifySms(email, '123456');
    await repo.resendEmail(email);
    await repo.checkEmailVerified(email);
  }

  const verifyPaths = [
    '/api/auth/send-sms-otp',
    '/api/auth/verify-sms-otp',
    '/api/auth/resend-verification',
    '/api/auth/verification-status',
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    server = _Server();
    final tokens = TokenStore();
    final api = ApiClient(
      Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = server
        ..interceptors.add(AuthInterceptor(tokens)),
    );
    repo = AuthRepositoryImpl(RemoteAuthService(api), LocalStorage(await SharedPreferences.getInstance()), tokens);
  });

  test('qeydiyyatın bileti dörd təsdiq sorğusunun hamısı ilə gedir', () async {
    expect((await repo.register(params)).isOk, isTrue);
    await verifyAll();
    for (final path in verifyPaths) {
      expect(server.ticketOf(path), 'bilet-qeydiyyat', reason: path);
    }
    // Qeydiyyatın özü bilet göndərmir.
    expect(server.ticketOf('/api/auth/register'), isNull);
  });

  test('təsdiqsiz girişin (403) bileti əvvəlkinin yerini tutur', () async {
    await repo.register(params);
    final outcome = (await repo.login(email: email, password: 'secret12', remember: true)).valueOrNull;
    expect(outcome, isA<NeedsVerification>());
    await verifyAll();
    for (final path in verifyPaths) {
      expect(server.ticketOf(path), 'bilet-giris', reason: path);
    }
  });

  test('bilet gəlməyibsə, başlıq yoxdur; sessiya açılandan sonra bilet unudulur', () async {
    await verifyAll();
    for (final path in verifyPaths) {
      expect(server.ticketOf(path), isNull, reason: path);
    }

    await repo.register(params);
    server.loginTicket = null;
    expect((await repo.completeRegistration(email)).valueOrNull, isA<LoggedIn>());
    await verifyAll();
    for (final path in verifyPaths) {
      expect(server.ticketOf(path), isNull, reason: path);
    }
  });
}
