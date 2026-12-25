import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/network/api_client.dart';
import 'package:tender/core/network/auth_interceptor.dart';
import 'package:tender/core/network/server_language.dart';
import 'package:tender/core/network/token_store.dart';
import 'package:tender/features/account/data/account_api.dart';
import 'package:tender/features/account/data/account_model.dart';
import 'package:tender/features/auth/data/services/remote_auth_service.dart';
import 'package:tender/features/auth/domain/entities/user.dart';
import 'package:tender/features/profile/data/services/remote_profile_service.dart';
import 'package:tender/features/profile/domain/entities/account_deletion.dart';

// Cavabların forması: docs/MOBILE-API.md, «Deleting the account».
class _FakeServer implements HttpClientAdapter {
  int status = 200;
  Object body = const {'ok': true};
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? stream, Future<void>? cancel) async {
    requests.add(options);
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

const _note = 'Hesab dərhal bağlanır. Məlumatlar 30 gündən sonra silinir.';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeServer server;
  late TokenStore tokens;
  late RemoteProfileService service;
  late RemoteAuthService auth;
  var language = 'az';

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    language = 'az';
    server = _FakeServer();
    tokens = TokenStore();
    await tokens.save('t1', persist: true);
    final api = ApiClient(
      Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = server
        ..interceptors.add(AuthInterceptor(tokens)),
    );
    final spoken = ServerLanguage(() => language);
    service = RemoteProfileService(AccountApi(api, spoken));
    auth = RemoteAuthService(api, spoken);
  });

  test('bənd yalnız serverin icazəsi ilə görünür', () {
    bool canDelete(Map<String, dynamic> json) => AccountModel.fromJson(json).canDelete;
    expect(canDelete(const {'features': {'account_delete': true}}), isTrue);
    expect(canDelete(const {'features': {'account_delete': false}}), isFalse);
    expect(canDelete(const {'features': {'intel': true}}), isFalse);
    expect(canDelete(const {}), isFalse);
  });

  group('birinci ekran', () {
    test('siyahılar, paket və komanda serverin sözləri ilə', () async {
      server.body = const {
        'ok': true,
        'may_delete': true,
        'refusal': null,
        'days': 30,
        'erase_on': '20.01.2027',
        'erase': ['Profil: ad, şirkət', 'Saxlanmış tenderlər'],
        'keep': ['Ödənişlər və paketlər', 'Komandanın lövhəsi: rəhbərindir'],
        'plan': {'name': 'Pro', 'until': '14.01.2027', 'note': 'Pro paketiniz 14.01.2027-dək aktivdir.'},
        'team': {'role': 'member', 'name': 'Nümunə', 'note': 'Siz «Nümunə» komandasından çıxacaqsınız.'},
        'note': _note,
      };
      expect(
        await service.fetchDeletion(),
        const AccountDeletion(
          erase: ['Profil: ad, şirkət', 'Saxlanmış tenderlər'],
          keep: ['Ödənişlər və paketlər', 'Komandanın lövhəsi: rəhbərindir'],
          planNote: 'Pro paketiniz 14.01.2027-dək aktivdir.',
          teamNote: 'Siz «Nümunə» komandasından çıxacaqsınız.',
          note: _note,
        ),
      );
      expect((server.requests.single.method, server.requests.single.path), ('GET', '/api/account/delete'));
    });

    test('komandanın rəhbəri: silmək olmaz, səbəb göstərilir', () async {
      server.body = const {
        'ok': true,
        'may_delete': false,
        'refusal': 'team',
        'title': 'Hesabı hələ silmək olmaz',
        'message': 'Əvvəlcə üzvləri komandadan çıxarın və ya bizə yazın.',
        'team': {'role': 'leader', 'name': 'Nümunə', 'members': 3, 'note': 'Komandada 3 aktiv üzv var.'},
      };
      expect(
        await service.fetchDeletion(),
        const AccountDeletion(
          refusal: DeletionRefusal.team,
          title: 'Hesabı hələ silmək olmaz',
          message: 'Əvvəlcə üzvləri komandadan çıxarın və ya bizə yazın.',
          teamNote: 'Komandada 3 aktiv üzv var.',
        ),
      );
    });

    test('tanınmayan səbəb də silməyə imkan vermir', () async {
      server.body = const {'ok': true, 'may_delete': false, 'refusal': 'staff', 'message': 'Burada silinmir.'};
      expect(
        await service.fetchDeletion(),
        const AccountDeletion(refusal: DeletionRefusal.other, message: 'Burada silinmir.'),
      );
    });
  });

  group('silmək', () {
    test('şifrə gedir, hesab bağlanır', () async {
      server.body = const {
        'ok': true,
        'success': true,
        'message': 'Hesabınız bağlandı.',
        'days': 30,
        'erase_on': '20.01.2027',
        'note': 'Məlumatlarınız 20.01.2027 tarixində silinəcək.',
      };
      expect(
        await service.deleteAccount('secret12'),
        const AccountDeleted(
          AccountClosed(message: 'Hesabınız bağlandı.', note: 'Məlumatlarınız 20.01.2027 tarixində silinəcək.'),
        ),
      );
      final request = server.requests.single;
      expect((request.method, request.path), ('POST', '/api/account/delete'));
      expect(request.data, {'password': 'secret12'});
      expect(request.headers['Authorization'], 'Bearer t1');
    });

    test('yanlış şifrə (400): serverin mətni, token qalır', () async {
      server
        ..status = 400
        ..body = const {'ok': false, 'success': false, 'message': 'Şifrə yanlışdır.', 'field': 'password'};
      expect(await service.deleteAccount('x'), const PasswordRefused('Şifrə yanlışdır.'));
      expect(await tokens.read(), 't1');
    });

    test('cəhdlər bitib (429): gözləmə vaxtı serverdəndir, token qalır', () async {
      server
        ..status = 429
        ..body = const {'ok': false, 'message': '15 dəqiqə sonra yenidən cəhd edin.', 'retry_after_seconds': 840};
      expect(
        await service.deleteAccount('x'),
        const PasswordRefused('15 dəqiqə sonra yenidən cəhd edin.', retryAfter: Duration(minutes: 14)),
      );
      expect(await tokens.read(), 't1');
    });

    test('komandaya üzv qoşulub (409) və silinməyən hesab (403): səbəb birinci ekranda', () async {
      server
        ..status = 409
        ..body = const {'ok': false, 'message': 'Əvvəlcə üzvləri çıxarın.', 'refusal': 'team'};
      expect(
        await service.deleteAccount('x'),
        const DeletionBlocked(AccountDeletion(refusal: DeletionRefusal.team, message: 'Əvvəlcə üzvləri çıxarın.')),
      );
      server
        ..status = 403
        ..body = const {'ok': false, 'message': 'Burada silinmir.'};
      expect(
        await service.deleteAccount('x'),
        const DeletionBlocked(AccountDeletion(refusal: DeletionRefusal.other, message: 'Burada silinmir.')),
      );
      expect(await tokens.read(), 't1');
    });

    test('sessiya bitib (401): token silinir, giriş ekranı açılır', () async {
      server
        ..status = 401
        ..body = const {'ok': false, 'message': 'Zəhmət olmasa daxil olun.'};
      final expired = expectLater(tokens.expired, emits(null));
      await expectLater(
        service.deleteAccount('x'),
        throwsA(isA<AppException>().having((e) => e.code, 'code', FailureCode.unauthorized)),
      );
      await expired;
      expect(await tokens.read(), isNull);
    });

    test('server xətası şifrənin xətası kimi göstərilmir', () async {
      server
        ..status = 502
        ..body = const {'message': 'x'};
      await expectLater(
        service.deleteAccount('x'),
        throwsA(isA<AppException>().having((e) => e.code, 'code', FailureCode.server)),
      );
    });
  });

  group('bərpa', () {
    test('silinmiş hesaba giriş ayrıca tanınır', () async {
      server
        ..status = 403
        ..body = const {'ok': false, 'pending_deletion': true, 'restore_ticket': 'bilet', 'title': 'T', 'message': 'M'};
      await expectLater(
        auth.login(email: 'eli@sirket.az', password: 'secret12'),
        throwsA(isA<AppException>()
            .having((e) => e.code, 'code', FailureCode.pendingDeletion)
            .having((e) => e.data?['restore_ticket'], 'bilet', 'bilet')),
      );
    });

    test('bilet gedir, cavab adi girişin cavabıdır', () async {
      server.body = const {
        'ok': true,
        'token': 't2',
        'token_type': 'Bearer',
        'user': {'id': 7, 'full_name': 'Aysel Quliyeva', 'email': 'aysel@example.test'},
        'message': 'Hesabınız bərpa olundu.',
      };
      final answer = await auth.restoreAccount('bilet');
      expect((answer.token, answer.user.id, answer.message), ('t2', '7', 'Hesabınız bərpa olundu.'));
      final request = server.requests.single;
      expect(request.path, '/api/auth/mobile/restore');
      expect(request.data, {'restore_ticket': 'bilet'});
    });
  });

  group('mətnlərin dili', () {
    Future<List<Object?>> languages() async {
      server.requests.clear();
      server.body = const {'ok': true, 'may_delete': true, 'token': 't2', 'user': {'id': 7}};
      await service.fetchDeletion();
      await service.deleteAccount('x');
      await auth.login(email: 'a@b.az', password: 'x');
      await auth.restoreAccount('bilet');
      return [for (final request in server.requests) request.queryParameters['lang']];
    }

    test('tətbiqin dili ilə eynidir', () async {
      expect(await languages(), ['az', 'az', 'az', 'az']);
      language = 'ru';
      expect(await languages(), ['ru', 'ru', 'ru', 'ru']);
    });

    test('ingiliscə serverdə yoxdur: dil göndərilmir', () async {
      language = 'en';
      expect(await languages(), [null, null, null, null]);
    });
  });
}
