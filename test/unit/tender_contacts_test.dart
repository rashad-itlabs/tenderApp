import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/network/api_client.dart';
import 'package:tender/features/tenders/data/models/tender_model.dart';
import 'package:tender/features/tenders/data/services/remote_tender_service.dart';
import 'package:tender/features/tenders/domain/entities/tender.dart';

// Cavabların forması serverin kodundandır (app/contacts_section.py, docs/MOBILE-API.md «Əlaqələr»).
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

const _noPlan = {
  'state': 'none',
  'message': 'Paketlə bunların hamısını görəcəksiniz',
  'note': 'Satınalmaya cavabdeh 2 nəfər',
  'url': '/my-account#plans',
  'link': 'Paket seç',
};

const _limit = {
  'state': 'limit',
  'message': 'Bu gün 50 təşkilat açmısınız',
  'note': 'Sabah yenidən 50 təşkilat aça bilərsiniz.',
  'url': '',
  'link': '',
};

Tender _tender(Object? contacts, {List<Object> persons = const []}) => TenderModel.fromDetailJson({
      'event_id': 5001,
      'tender': {'event_name': 'Nasos', 'contact_persons': persons, 'contacts': contacts},
    }).toEntity();

void main() {
  group('tender.contacts', () {
    test('pullu hesab: say və qalan limit', () {
      final t = _tender(const {'people': 2, 'left': 49, 'opened': false, 'pays': true, 'refusal': null});
      expect(t.contacts, isEmpty);
      expect(t.hiddenContacts, const HiddenContacts(people: 2, left: 49));
    });

    test('bu gün açılmış təşkilat', () {
      final t = _tender(const {'people': 1, 'left': 0, 'opened': true, 'pays': true, 'refusal': null});
      expect(t.hiddenContacts, const HiddenContacts(people: 1, left: 0, opened: true));
    });

    test('pulsuz günlər: düymənin yerində paket təklifi', () {
      final refusal = _tender(const {'people': 2, 'left': 0, 'opened': false, 'refusal': _noPlan}).hiddenContacts!.refusal!;
      expect((refusal.message, refusal.needsPlan), ('Paketlə bunların hamısını görəcəksiniz', true));
    });

    test('limit bitib: paket təklif olunmur', () {
      final refusal = _tender(const {'people': 2, 'left': 0, 'opened': false, 'refusal': _limit}).hiddenContacts!.refusal!;
      expect((refusal.note, refusal.needsPlan), ('Sabah yenidən 50 təşkilat aça bilərsiniz.', false));
    });

    test('şəxs göstərilməyib və ya admindir', () {
      expect(_tender(null).hiddenContacts, isNull);
      final admin = _tender(null, persons: const [
        {'fullName': 'Aysel Quliyeva', 'phoneNumber': '0125551122'},
      ]);
      expect((admin.contacts.single.name, admin.hiddenContacts), ('Aysel Quliyeva', null));
    });
  });

  group('POST /api/contacts/open', () {
    late _FakeServer server;
    late RemoteTenderService service;

    setUp(() {
      server = _FakeServer();
      service = RemoteTenderService(
        ApiClient(Dio(BaseOptions(baseUrl: 'https://example.test'))..httpClientAdapter = server),
      );
    });

    test('tenderin nömrəsi göndərilir, şəxslər gəlir', () async {
      server.body = const {
        'ok': true,
        'title': 'Nümunə məktəb',
        'people': [
          {
            'id': 7,
            'name': 'Aygün Əliyeva',
            'position': 'Mütəxəssis',
            'phone': '+994125550101',
            'phone_label': '+994 12 555 01 01',
            'phone_ext': '105',
            'phone_text': '',
            'email': 'aygun@example.test',
          },
          {'id': 0, 'name': '', 'position': '', 'phone': '', 'phone_label': '', 'phone_text': '555-01', 'email': ''},
        ],
        'used': 1,
        'limit': 50,
      };
      final answer = await service.openContacts('5001');
      final request = server.requests.single;
      expect((request.method, request.path), ('POST', '/api/contacts/open'));
      expect(request.data, {'tender': 5001});
      expect(
        answer,
        const ContactsOpened([
          TenderContact(
            name: 'Aygün Əliyeva',
            position: 'Mütəxəssis',
            phone: '+994125550101',
            phoneLabel: '+994 12 555 01 01',
            phoneExt: '105',
            email: 'aygun@example.test',
          ),
          TenderContact(name: '555-01', phoneNote: '555-01'),
        ], used: 1),
      );
    });

    test('imtinalar serverin sözləri ilə qayıdır', () async {
      for (final (status, body, needsPlan) in [
        (403, _noPlan, true),
        (403, _limit, false),
        (404, const {'state': 'nobody', 'message': 'Bu təşkilat üzrə əlaqə tapılmadı.', 'note': ''}, false),
      ]) {
        server
          ..status = status
          ..body = {'ok': false, ...body};
        final answer = await service.openContacts('5001');
        expect(answer, isA<ContactsRefused>());
        final refusal = (answer as ContactsRefused).refusal;
        expect((refusal.message, refusal.needsPlan), (body['message'], needsPlan));
      }
    });

    test('qalan xətalar xəta kimi qalır', () async {
      for (final (status, body, code) in [
        (429, const {'ok': false, 'message': 'Bir az gözləyin'}, FailureCode.rateLimited),
        (404, const {'detail': 'Not Found'}, FailureCode.notFound),
        (403, const {'detail': 'x', 'is_approved': false}, FailureCode.pendingApproval),
        (500, const {'detail': 'x'}, FailureCode.server),
      ]) {
        server
          ..status = status
          ..body = body;
        await expectLater(
          service.openContacts('5001'),
          throwsA(isA<AppException>().having((e) => e.code, 'code', code)),
        );
      }
    });
  });
}
