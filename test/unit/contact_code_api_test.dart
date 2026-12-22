import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/network/api_client.dart';
import 'package:tender/features/account/data/account_api.dart';
import 'package:tender/features/profile/data/services/remote_profile_service.dart';
import 'package:tender/features/profile/domain/entities/contact_code.dart';

// Cavabların forması serverin kodundandır (app/phone_change.py, app/email_change.py,
// docs/MOBILE-API.md «Changing the phone number», «Changing the e-mail»).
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

void main() {
  late _FakeServer server;
  late RemoteProfileService service;

  setUp(() {
    server = _FakeServer();
    service = RemoteProfileService(
      AccountApi(ApiClient(Dio(BaseOptions(baseUrl: 'https://example.test'))..httpClientAdapter = server)),
    );
  });

  Map<String, dynamic> sentBody() => switch (server.requests.single.data) {
        final String text => jsonDecode(text) as Map<String, dynamic>,
        final Map<String, dynamic> map => map,
        final other => throw StateError('$other'),
      };

  group('nömrə', () {
    test('kod yeni nömrəyə gedir, vaxtlar serverdəndir', () async {
      server.body = const {
        'ok': true,
        'phone': '+994 (55) 111-22-33',
        'otp_ttl_seconds': 300,
        'resend_cooldown_seconds': 60,
      };
      final sent = await service.requestCode(ContactChannel.phone, '+994551112233');
      expect(server.requests.single.path, '/api/user/phone/code');
      expect(sentBody(), {'phone': '+994551112233'});
      expect(
        sent,
        const ContactCode(
          channel: ContactChannel.phone,
          to: '+994 (55) 111-22-33',
          validFor: Duration(minutes: 5),
          resendAfter: Duration(minutes: 1),
        ),
      );
    });

    test('düzgün kod hesabın yeni nömrəsini qaytarır', () async {
      server.body = const {'ok': true, 'phone': '+994 (55) 111-22-33'};
      expect(await service.confirmCode(ContactChannel.phone, '123456'), '+994 (55) 111-22-33');
      expect(server.requests.single.path, '/api/user/phone');
      expect(sentBody(), {'code': '123456'});
    });
  });

  group('e-poçt', () {
    test('kod yeni ünvana məktubla gedir: 15 dəqiqə, bir dəqiqədən sonra yenisi', () async {
      server.body = const {
        'ok': true,
        'message': 'Kod yeni ünvana göndərildi. Gələnlər qutusuna və Spam qovluğuna baxın.',
        'email': 'yeni@sirket.az',
        'otp_ttl_seconds': 900,
        'resend_cooldown_seconds': 60,
      };
      final sent = await service.requestCode(ContactChannel.email, 'yeni@sirket.az');
      expect(server.requests.single.path, '/api/user/email/code');
      expect(sentBody(), {'email': 'yeni@sirket.az'});
      expect(
        sent,
        const ContactCode(
          channel: ContactChannel.email,
          to: 'yeni@sirket.az',
          validFor: Duration(minutes: 15),
          resendAfter: Duration(minutes: 1),
        ),
      );
    });

    test('kod artıq gedibsə, server ünvanı qaytarmasa da pəncərə yazılan ünvanı göstərir', () async {
      server.body = const {'ok': true, 'message': 'Kod artıq göndərilib. Məktubu gözləyin.'};
      final sent = await service.requestCode(ContactChannel.email, 'yeni@sirket.az');
      expect(sent.to, 'yeni@sirket.az');
    });

    test('düzgün kod hesabın yeni ünvanını qaytarır', () async {
      server.body = const {'ok': true, 'message': 'E-poçt ünvanınız dəyişdirildi.', 'email': 'yeni@sirket.az'};
      expect(await service.confirmCode(ContactChannel.email, '654321'), 'yeni@sirket.az');
      expect(server.requests.single.path, '/api/user/email');
      expect(sentBody(), {'code': '654321'});
    });

    test('başqa hesabın ünvanı: serverin səbəbi göstərilir', () async {
      server
        ..status = 400
        ..body = const {
          'ok': false,
          'code': 'email_taken',
          'field': 'email',
          'message': 'Bu e-poçt ünvanı artıq istifadə olunur.',
        };
      await expectLater(
        service.requestCode(ContactChannel.email, 'tutulub@sirket.az'),
        throwsA(isA<AppException>().having((e) => e.message, 'message', 'Bu e-poçt ünvanı artıq istifadə olunur.')),
      );
    });
  });

  for (final channel in ContactChannel.values) {
    group('${channel.key}: kodun rəddi', () {
      for (final (answer, code) in [('expired', FailureCode.otpExpired), ('max_attempts', FailureCode.otpAttempts)]) {
        test('$answer — yalnız yeni kod kömək edir', () async {
          server
            ..status = 400
            ..body = {'ok': false, 'code': answer, 'message': 'Yeni kod istəyin.'};
          await expectLater(
            service.confirmCode(channel, '123456'),
            throwsA(isA<AppException>().having((e) => (e.code, e.message), 'code', (code, 'Yeni kod istəyin.'))),
          );
        });
      }

      test('yanlış kod: serverin səbəbi qalır', () async {
        server
          ..status = 400
          ..body = const {
            'ok': false,
            'code': 'wrong_code',
            'message': 'Kod yanlışdır. Qalan cəhd: 4',
            'remaining_attempts': 4,
          };
        await expectLater(
          service.confirmCode(channel, '111111'),
          throwsA(isA<AppException>()
              .having((e) => e.code, 'code', isNot(anyOf(FailureCode.otpExpired, FailureCode.otpAttempts)))
              .having((e) => e.message, 'message', 'Kod yanlışdır. Qalan cəhd: 4')),
        );
      });
    });
  }
}
