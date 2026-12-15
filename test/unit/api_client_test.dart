import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/network/api_client.dart';
import 'package:tender/core/network/api_error.dart';
import 'package:tender/core/network/auth_interceptor.dart';
import 'package:tender/core/network/token_store.dart';

class _FakeAdapter implements HttpClientAdapter {
  int status = 200;
  Object body = const {'ok': true};
  String contentType = Headers.jsonContentType;
  final requests = <RequestOptions>[];

  /// Sorğu serverdə olarkən baş verən hadisə.
  Future<void> Function()? onFetch;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? stream, Future<void>? cancel) async {
    requests.add(options);
    await onFetch?.call();
    return ResponseBody.fromString(
      body is String ? body as String : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [contentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Matcher _throwsCode(FailureCode code, [String? message]) => throwsA(
      isA<AppException>().having((e) => e.code, 'code', code).having((e) => e.message, 'message', message),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeAdapter server;
  late TokenStore tokens;
  late ApiClient api;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    server = _FakeAdapter();
    tokens = TokenStore();
    api = ApiClient(
      Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = server
        ..interceptors.add(AuthInterceptor(tokens)),
    );
  });

  group('Sessiya tokeni', () {
    test('token varsa, hər sorğuya əlavə olunur', () async {
      await api.get('/a');
      await tokens.save('t1', persist: true);
      await api.get('/b');
      expect(server.requests.first.headers['Authorization'], isNull);
      expect(server.requests.last.headers['Authorization'], 'Bearer t1');
    });

    test('401 tokeni silir və siqnal verir', () async {
      await tokens.save('t1', persist: true);
      final expired = expectLater(tokens.expired, emits(null));
      server
        ..status = 401
        ..body = {'detail': 'Zəhmət olmasa daxil olun.'};
      await expectLater(api.get('/a'), _throwsCode(FailureCode.unauthorized, 'Zəhmət olmasa daxil olun.'));
      await expired;
      expect(await tokens.read(), isNull);
    });

    test('köhnə sorğunun gecikmiş 401-i yeni sessiyanı bağlamır', () async {
      await tokens.save('old', persist: true);
      server
        ..status = 401
        ..onFetch = () => tokens.save('new', persist: true);
      await expectLater(api.get('/a'), throwsA(isA<AppException>()));
      expect(await tokens.read(), 'new');
    });

    test('"yadda saxla" seçilməyibsə, token diskə yazılmır', () async {
      await tokens.save('t1', persist: false);
      expect(await tokens.read(), 't1');
      expect(await TokenStore().read(), isNull);
    });
  });

  group('Xətalar', () {
    test('HTML cavab server xətasıdır', () async {
      server
        ..contentType = 'text/html'
        ..body = '<html>Cloudflare</html>';
      await expectLater(api.get('/a'), _throwsCode(FailureCode.server));
      server.status = 403;
      await expectLater(api.get('/a'), _throwsCode(FailureCode.server));
    });

    test('status kodları', () {
      FailureCode code(int status, [Map<String, dynamic> data = const {}]) => ApiError.fromResponse(status, data).code;
      expect(code(400), FailureCode.rejected);
      expect(code(403), FailureCode.subscriptionRequired);
      expect(code(403, {'requires_verification': true}), FailureCode.verificationRequired);
      expect(code(403, {'is_approved': false}), FailureCode.pendingApproval);
      expect(code(404), FailureCode.notFound);
      expect(code(429), FailureCode.rateLimited);
      expect(code(502), FailureCode.server);
    });

    test('FastAPI-nin sahə xətaları (siyahı) istifadəçiyə mətn kimi çıxmır', () {
      final e = ApiError.fromResponse(422, {
        'detail': [
          {'loc': ['body', 'email'], 'msg': 'field required'},
        ],
      });
      expect((e.code, e.message), (FailureCode.rejected, null));
    });

    test('bağlantı xətası', () {
      final e = DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionTimeout);
      expect(ApiError.from(e).code, FailureCode.network);
    });
  });
}
