import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/app/router/app_routes.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/network/api_client.dart';
import 'package:tender/features/notifications/data/models/notification_model.dart';
import 'package:tender/features/notifications/data/push/push_messaging.dart';
import 'package:tender/features/notifications/data/push/push_service.dart';
import 'package:tender/features/notifications/data/push_api.dart';
import 'package:tender/features/notifications/data/services/app_notification_service.dart';
import 'package:tender/features/notifications/data/services/notification_service.dart';
import 'package:tender/features/notifications/domain/entities/app_notification.dart';
import 'package:tender/features/notifications/domain/entities/push_kind.dart';
import 'package:tender/features/notifications/presentation/push_route.dart';

// Cavabların forması serverin kodundandır (app/app_push.py, docs/MOBILE-API.md §9).
class _FakeServer implements HttpClientAdapter {
  final answers = <String, (int, Object)>{};
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? stream, Future<void>? cancel) async {
    requests.add(options);
    final (status, body) = answers[options.path] ?? (200, const {'ok': true});
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}

  Map<String, dynamic> body(RequestOptions r) => switch (r.data) {
        final String text => jsonDecode(text) as Map<String, dynamic>,
        final Map<String, dynamic> map => map,
        final other => throw StateError('$other'),
      };

  List<String> get paths => [for (final r in requests) r.path];
}

const _off = (404, {'ok': false, 'message': 'Not Found'});

class _Feed implements NotificationService {
  _Feed(this.items);

  final List<NotificationModel> items;
  final read = <String>[];
  var allRead = 0;

  @override
  Future<List<NotificationModel>> fetchNotifications() async => items;

  @override
  Future<void> markRead(String id) async => read.add(id);

  @override
  Future<void> markAllRead() async => allRead++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Messaging implements PushMessaging {
  bool allowed = true;
  String? currentToken = 'fcm-token-1';
  PushMessage? launch;
  var launchReads = 0;
  final refresh = StreamController<String>.broadcast();
  final incoming = StreamController<PushMessage>.broadcast();
  final taps = StreamController<PushMessage>.broadcast();

  @override
  String get platform => 'ios';

  @override
  Future<bool> requestPermission() async => allowed;

  @override
  Future<String?> token() async => currentToken;

  @override
  Stream<String> get tokenRefresh => refresh.stream;

  @override
  Stream<PushMessage> get foreground => incoming.stream;

  @override
  Stream<PushMessage> get opened => taps.stream;

  @override
  Future<PushMessage?> initial() async {
    launchReads++;
    return launch;
  }
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  late _FakeServer server;
  late PushApi api;

  setUp(() {
    server = _FakeServer();
    api = PushApi(ApiClient(Dio(BaseOptions(baseUrl: 'https://example.test'))..httpClientAdapter = server));
  });

  group('API', () {
    test('telefon qeyd olunur: paketi bildiriş alırmı', () async {
      server.answers['/api/mobile/devices'] = (200, {'ok': true, 'notifications': false});
      expect(await api.registerDevice('fcm-token-1', 'android'), isFalse);
      expect(server.body(server.requests.single), {'token': 'fcm-token-1', 'platform': 'android'});
    });

    test('siyahı: tanınmayan növ göstərilmir, vaxtlar Bakı vaxtıdır', () async {
      server.answers['/api/mobile/notifications'] = (200, {
        'items': [
          {'id': 12, 'kind': 'change', 'title': 'Tenderin son tarixi dəyişib', 'body': 'Kabel\nYeni son tarix: 30.12.2026 18:00',
           'tender_id': 901, 'url': 'https://tender.az/tender/901', 'created_at': '2026-12-23 13:00:00', 'read_at': null},
          {'id': 11, 'kind': 'plan_end', 'title': 'Paketiniz sabah bitir', 'body': '«Korporativ» paketi 24.12.2026 tarixində bitir.',
           'tender_id': null, 'url': 'https://tender.az/pricing', 'created_at': '2026-12-23 09:00:00', 'read_at': '2026-12-23 10:00:00'},
          {'id': 10, 'kind': 'payment', 'title': 'Ödəniş', 'body': '', 'created_at': '2026-12-22 09:00:00'},
        ],
        'page': 1, 'pages': 1, 'total': 3, 'unread': 1,
      });
      final page = await api.fetchPage(1);
      expect(server.requests.single.queryParameters, {'page': '1'});
      expect((page.pages, page.unread), (1, 1));
      final [change, ending] = page.items;
      expect((change.id, change.type, change.tenderId, change.isRead), ('app:12', NotificationType.deadlineChanged, '901', false));
      expect(change.body, 'Kabel\nYeni son tarix: 30.12.2026 18:00');
      expect(change.createdAt, DateTime.utc(2026, 12, 23, 9).toLocal());
      expect((ending.type, ending.tenderId, ending.isRead), (NotificationType.planEnding, null, true));
    });

    test('oxunanlar serverə rəqəm kimi gedir', () async {
      await api.markRead(['12', '13']);
      await api.markAllRead();
      expect([for (final r in server.requests) server.body(r)], [
        {'ids': [12, 13]},
        {'all': true},
      ]);
    });

    test('növlər: oxunur və dəyişir', () async {
      const kinds = {
        'ok': true,
        'kinds': [
          {'kind': 'tender', 'title': 'Yeni uyğun tenderlər', 'on': true},
          {'kind': 'plan_end', 'title': 'Paketin bitməsi', 'on': false},
        ],
      };
      server.answers['/api/mobile/notifications/kinds'] = (200, kinds);
      expect(await api.fetchKinds(), const [
        PushKind(kind: 'tender', title: 'Yeni uyğun tenderlər', on: true),
        PushKind(kind: 'plan_end', title: 'Paketin bitməsi', on: false),
      ]);
      await api.setKind('plan_end', on: false);
      expect(server.requests.last.method, 'POST');
      expect(server.body(server.requests.last), {'kind': 'plan_end', 'on': false});
    });
  });

  group('siyahı', () {
    final today = DateTime.now();
    NotificationModel feedTender(String id) =>
        NotificationModel(id: 'tender:$id', type: NotificationType.newTender, createdAt: today, tenderId: id);
    final feedDeadline = NotificationModel(id: 'deadline:x:2', type: NotificationType.deadlineSoon, createdAt: today, count: 2);
    final approved = NotificationModel(id: 'approved', type: NotificationType.profile, createdAt: _past);

    test('server bağlıdırsa (404), yalnız lent', () async {
      server.answers['/api/mobile/notifications'] = _off;
      final feed = _Feed([feedTender('901'), approved]);
      final service = AppNotificationService(api, feed);
      expect(await service.fetchNotifications(), feed.items);
      await service.markAllRead();
      expect(server.paths, ['/api/mobile/notifications']);
      expect(feed.allRead, 1);
    });

    test('serverinki və lent birlikdə, eyni tender iki dəfə deyil', () async {
      server.answers['/api/mobile/notifications'] = (200, {
        'items': [
          {'id': 5, 'kind': 'tender', 'title': '🔔 Yeni Tender: Kabel', 'body': 'İdarə', 'tender_id': 901,
           'created_at': _baku(today), 'read_at': null},
          {'id': 4, 'kind': 'deadline', 'title': '⏳ Son tarix yaxınlaşır', 'body': 'Kabel', 'tender_id': 902,
           'created_at': _baku(today), 'read_at': null},
        ],
        'pages': 1, 'unread': 2,
      });
      final feed = _Feed([feedTender('901'), feedTender('903'), feedDeadline, approved]);
      final service = AppNotificationService(api, feed);
      expect([for (final n in await service.fetchNotifications()) n.id], ['app:5', 'app:4', 'tender:903', 'approved']);

      await service.markRead('app:5');
      await service.markRead('tender:903');
      await service.markAllRead();
      expect(server.body(server.requests[1]), {'ids': [5]});
      expect(server.body(server.requests[2]), {'all': true});
      expect(feed.read, ['tender:903']);
      expect(feed.allRead, 1);
    });
  });

  group('push xidməti', () {
    late _Messaging messaging;
    late FirebasePushService push;

    setUp(() {
      messaging = _Messaging();
      push = FirebasePushService(messaging, api);
    });

    test('girişdən sonra token qeyd olunur, yenisi də; çıxışda silinir', () async {
      await push.start();
      await push.start(); // ikinci dəfə heç nə
      messaging.refresh.add('fcm-token-2');
      await _settle();
      expect(server.paths, ['/api/mobile/devices', '/api/mobile/devices']);
      expect([for (final r in server.requests) server.body(r)], [
        {'token': 'fcm-token-1', 'platform': 'ios'},
        {'token': 'fcm-token-2', 'platform': 'ios'},
      ]);

      await push.stop();
      expect(server.paths.last, '/api/mobile/devices/remove');
      expect(server.body(server.requests.last), {'token': 'fcm-token-2'});
      messaging.refresh.add('fcm-token-3');
      await _settle();
      expect(server.requests, hasLength(3));
    });

    test('icazə yoxdursa, qeyd olunmur; sessiya bitəndə silinmir', () async {
      messaging.allowed = false;
      await push.start();
      await push.stop(unregister: false);
      expect(server.requests, isEmpty);
    });

    test('icazənin cavabı tətbiqin hadisələrinə verilir', () async {
      final answers = <bool>[];
      messaging.allowed = false;
      await FirebasePushService(messaging, api, onPermission: answers.add).start();
      expect(answers, [false]);
    });

    test('server push-ları açmayıbsa (404), səssizcə keçir', () async {
      server.answers['/api/mobile/devices'] = _off;
      await push.start();
      expect(server.paths, ['/api/mobile/devices']);
    });

    test('tətbiqi açan push bir dəfə, sonrakılar axınla', () async {
      const launch = PushMessage(title: 'A', data: {'id': '1', 'kind': 'tender', 'tender_id': '901', 'count': '1'});
      const later = PushMessage(title: 'B', data: {'id': '2', 'kind': 'plan_end', 'count': '1'});
      const arrived = PushMessage(title: 'C');
      messaging.launch = launch;
      final taps = <PushMessage>[];
      final arrivals = <PushMessage>[];
      push.taps.listen(taps.add);
      push.arrivals.listen(arrivals.add);

      // Girişdən əvvəl bilinir, amma ekranı yalnız girişdən sonra açır.
      expect(await push.launch, launch);
      await _settle();
      expect(taps, isEmpty);

      await push.start();
      messaging.taps.add(later);
      messaging.incoming.add(arrived);
      await _settle();
      await push.stop();
      await push.start();
      await _settle();
      expect(taps, [launch, later]);
      expect(messaging.launchReads, 1);
      expect(arrivals, [arrived]);
    });
  });

  group('toxunuş', () {
    test('bir neçəsi birlikdə: siyahı; paket: tariflər; qalanı: tender', () {
      expect(pushRoute(const {'kind': 'tender', 'tender_id': '', 'count': '4'}), AppRoutes.notifications);
      expect(pushRoute(const {'kind': 'plan_end', 'tender_id': '', 'count': '1'}), AppRoutes.pricing);
      expect(pushRoute(const {'kind': 'deadline', 'tender_id': '901', 'count': '1'}), '/tender/901');
      expect(pushRoute(const {}), AppRoutes.notifications);
    });

    test('oxunmuş sayılan: yalnız tək push', () {
      expect(pushNotificationId(const {'id': '7', 'count': '1'}), 'app:7');
      expect(pushNotificationId(const {'id': '7', 'count': '3'}), isNull);
      expect(pushNotificationId(const {}), isNull);
    });
  });

  test('server bağlıdırsa, növlər də 404', () async {
    server.answers['/api/mobile/notifications/kinds'] = _off;
    await expectLater(
      AppNotificationService(api, _Feed(const [])).fetchKinds(),
      throwsA(isA<AppException>().having((e) => e.code, 'code', FailureCode.notFound)),
    );
  });
}

final _past = DateTime(2026, 12, 1);

/// Cihazın vaxtı Bakı vaxtı ilə, serverin yazdığı kimi.
String _baku(DateTime local) {
  final b = local.toUtc().add(const Duration(hours: 4));
  String two(int v) => v.toString().padLeft(2, '0');
  return '${b.year}-${two(b.month)}-${two(b.day)} ${two(b.hour)}:${two(b.minute)}:${two(b.second)}';
}
