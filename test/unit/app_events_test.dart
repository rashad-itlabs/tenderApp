import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tender/core/analytics/app_events.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/network/api_client.dart';
import 'package:tender/core/network/api_error.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/core/storage/local_storage.dart';
import 'package:tender/core/utils/json_x.dart';

/// Uydurma server: açarın cavabı və gələn sorğular.
class _Api implements AppEventsApi {
  /// `null`: əlaqə yoxdur.
  bool? on = true;

  /// `false`: əlaqə yoxdur, sorğu serverə çatmır.
  bool online = true;
  final bodies = <Json>[];
  final steps = <String>[];
  final clicks = <Json>[];

  List<Json> get events => [for (final b in bodies) ...(b['events'] as List).cast<Json>()];

  @override
  Future<bool?> enabled() async => online ? on : null;

  @override
  Future<bool> send(Json body) async {
    if (!online) return false;
    bodies.add(body);
    return true;
  }

  @override
  Future<void> registerStep(String step) async => steps.add(step);

  @override
  Future<void> clientEvent(Json body) async => clicks.add(body);
}

/// Sorğuların cavabı: status və gövdə (`null` — boş), və ya əlaqə yoxdur.
class _Server implements HttpClientAdapter {
  final answers = <String, (int, Object?)>{};
  bool online = true;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? stream, Future<void>? cancel) async {
    if (!online) throw DioException.connectionError(requestOptions: options, reason: 'əlaqə yoxdur');
    requests.add(options);
    final (status, body) = answers[options.path] ?? (204, null);
    return body == null
        ? ResponseBody.fromString('', status)
        : ResponseBody.fromString(jsonEncode(body), status, headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          });
  }

  @override
  void close({bool force = false}) {}

  Object? body(RequestOptions r) => r.data is String ? jsonDecode(r.data as String) : r.data;
}

const _version = '1.0.2+15';

Future<void> _idle() => Future<void>.delayed(Duration.zero);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalStorage storage;
  late _Api api;
  var now = Duration.zero;

  /// Telefon yatıb: Stopwatch dayanıb, telefonun saatı getdikcə.
  var slept = Duration.zero;
  final made = <AppEvents>[];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = LocalStorage(await SharedPreferences.getInstance());
    api = _Api();
    now = Duration.zero;
    slept = Duration.zero;
  });

  tearDown(() {
    for (final e in made) {
      e.dispose();
    }
    made.clear();
  });

  AppEvents build({Duration every = const Duration(hours: 1), AppEventsApi? using, String? version = _version}) {
    final events = AppEvents(
      using ?? api,
      storage,
      os: 'android',
      every: every,
      clock: () => now,
      wall: () => DateTime(2026, 12, 24, 20).add(now + slept),
      version: () async => version,
    );
    made.add(events);
    return events;
  }

  Future<AppEvents> started({String? version = _version}) async {
    final events = build(version: version)..start();
    await _idle();
    return events;
  }

  Future<void> flush(AppEvents events) async {
    events.flush();
    await _idle();
  }

  test('ilk açılış: app_open first = 1, os və versiya ilə; ikinci açılışda first yoxdur', () async {
    await flush(await started());
    expect(api.bodies.single['os'], 'android');
    expect(api.bodies.single['v'], _version);
    expect(api.events.single, {'event': 'app_open', 'from': 'icon', 'first': 1, 'ago': 0});

    api.bodies.clear();
    await flush(await started());
    expect(api.events.single, {'event': 'app_open', 'from': 'icon', 'ago': 0});
  });

  test('server "events": false verəndə heç nə toplanmır və göndərilmir, ilk açılış da sonraya qalır', () async {
    api.on = false;
    final events = await started();
    events
      ..screen(AppScreen.home)
      ..stop(StopWhat.contacts);
    await flush(events);
    expect(api.bodies, isEmpty);

    api.on = true;
    await flush(await started());
    expect(api.events.single['first'], 1);
  });

  test('meta-ya cavab gəlməyibsə, hadisələr gözləyir və meta yenə soruşulur', () async {
    api.online = false;
    final events = await started();
    events.screen(AppScreen.login);
    await flush(events);
    expect(api.bodies, isEmpty);

    api.online = true;
    await flush(events); // meta yenə soruşulur
    await flush(events);
    expect([for (final e in api.events) e['event']], ['app_open', 'app_screen']);
  });

  test('server cavab verənə qədər hadisələr yaddaşda gözləyir', () async {
    final answer = Completer<bool?>();
    final slow = _SlowApi(answer.future);
    final events = build(using: slow)..start();
    events.screen(AppScreen.login);
    await flush(events);
    expect(slow.bodies, isEmpty);
    answer.complete(true);
    await _idle();
    await flush(events);
    expect([for (final e in slow.events) e['event']], ['app_open', 'app_screen']);
  });

  test('versiya oxunmadısa, heç nə göndərilmir', () async {
    final events = await started(version: null);
    events.screen(AppScreen.home);
    await flush(events);
    expect(api.bodies, isEmpty);
  });

  test('versiya tətbiqə yığılan pubspec.yaml-dakı ilə eynidir', () async {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(await pubspecVersion(), line.substring('version:'.length).trim());
  });

  test('ekran: serverin adı ilə, eyni ekran ardıcıl iki dəfə yazılmır', () async {
    final events = await started();
    events
      ..screen(AppScreen.pastTenders)
      ..screen(AppScreen.pastTenders)
      ..screen(null)
      ..screen(AppScreen.profileEdit);
    await flush(events);
    expect([for (final e in api.events.skip(1)) e['screen']], ['past_tenders', 'profile_edit']);
  });

  test('açılışdan dərhal sonra bildirişə toxunuş: açılış bildirişdəndir; tanınmayan növ yazılmır', () async {
    final events = await started();
    now = const Duration(seconds: 3);
    events
      ..pushOpened('deadline')
      ..pushOpened('promo');
    await flush(events);
    expect(api.events.first['from'], 'push');
    expect([for (final e in api.events.skip(1)) e], [
      {'event': 'app_push_open', 'kind': 'deadline', 'ago': 0},
    ]);
  });

  test('açılışdan çox sonra toxunuş açılışı dəyişmir', () async {
    final events = await started();
    now = const Duration(seconds: 40);
    events.pushOpened('tender');
    await flush(events);
    expect(api.events.first['from'], 'icon');
    expect(api.events.first['ago'], 40);
  });

  test('bildirişlərə icazə yalnız cavab dəyişəndə yazılır, yaddaşa göndəriləndə düşür', () async {
    var events = await started();
    events
      ..pushAnswer(granted: true)
      ..pushAnswer(granted: true);
    expect(storage.getString(StorageKeys.pushAnswer), isNull);
    await flush(events);
    expect(api.events.where((e) => e['event'] == 'app_push_ask').toList(), [
      {'event': 'app_push_ask', 'answer': 'yes', 'ago': 0},
    ]);

    api.bodies.clear();
    events = await started();
    events
      ..pushAnswer(granted: true)
      ..pushAnswer(granted: false);
    await flush(events);
    expect([for (final e in api.events.where((e) => e['event'] == 'app_push_ask')) e['answer']], ['no']);
  });

  test('yüklənmə xətası: ekran və kod; şəbəkə yoxdursa "net"; kod bilinmirsə yazılmır', () async {
    final events = await started();
    events
      ..error(const Failure(FailureCode.server, null, 502))
      ..screen(AppScreen.tenders)
      ..error(const Failure(FailureCode.server, null, 502))
      ..error(const Failure(FailureCode.network))
      ..error(const Failure(FailureCode.unknown));
    await flush(events);
    expect([for (final e in api.events.where((e) => e['event'] == 'app_error')) e], [
      {'event': 'app_error', 'screen': 'tenders', 'code': 502, 'ago': 0},
      {'event': 'app_error', 'screen': 'tenders', 'code': 'net', 'ago': 0},
    ]);
  });

  test('əlaqə yoxdursa, hadisələr qalır və əlaqə qayıdanda bir dəfə gedir; ago hadisənin anındandır', () async {
    final events = await started();
    api.online = false;
    now = const Duration(seconds: 5);
    events
      ..screen(AppScreen.tenders)
      ..error(const Failure(FailureCode.network));
    await flush(events);
    now = const Duration(seconds: 20);
    await flush(events);
    expect(api.bodies, isEmpty);

    api.online = true;
    now = const Duration(seconds: 65);
    events.screen(AppScreen.home);
    await flush(events);
    expect(api.events, [
      {'event': 'app_open', 'from': 'icon', 'first': 1, 'ago': 65},
      {'event': 'app_screen', 'screen': 'tenders', 'ago': 60},
      {'event': 'app_error', 'screen': 'tenders', 'code': 'net', 'ago': 60},
      {'event': 'app_screen', 'screen': 'home', 'ago': 0},
    ]);

    // Server cavab verib: ikinci dəfə getmir.
    await flush(events);
    expect(api.bodies, hasLength(1));
    expect(storage.getBool(StorageKeys.appOpened), isTrue);
  });

  test('əlaqə yoxdursa, yaddaşda son 30 hadisə qalır; bir sorğuda 30-dan çox getmir', () async {
    final events = await started();
    api.online = false;
    for (var i = 0; i < 40; i++) {
      now = Duration(seconds: i + 1);
      events.screen(i.isEven ? AppScreen.tenders : AppScreen.tender);
    }
    await flush(events);
    api.online = true;
    await flush(events);
    expect(api.bodies, hasLength(1));
    expect(api.events, hasLength(30));
    expect(api.events.first['ago'], 29); // 11-ci saniyənin ekranı
    expect(api.events.any((e) => e['event'] == 'app_open'), isFalse);
  });

  test('bir saatdan köhnə hadisə göndərilmir', () async {
    final events = await started();
    api.online = false;
    await flush(events);
    now = const Duration(minutes: 61);
    api.online = true;
    events.screen(AppScreen.home);
    await flush(events);
    expect(api.events, [
      {'event': 'app_screen', 'screen': 'home', 'ago': 0},
    ]);
  });

  test('cavab gözlənilərkən ikinci sorğu getmir', () async {
    final answer = Completer<bool>();
    final held = _HeldApi(answer.future);
    final events = build(using: held)..start();
    await _idle();
    await flush(events);
    events.screen(AppScreen.home);
    await flush(events);
    expect(held.bodies, hasLength(1));

    answer.complete(true);
    await _idle();
    await flush(events);
    expect(held.bodies, hasLength(2));
  });

  test('arxa plana keçəndə göndərilir; 30 dəqiqədən sonra qayıdanda yenidən açılış', () async {
    final events = await started();
    events.didChangeAppLifecycleState(AppLifecycleState.paused);
    await _idle();
    expect(api.events.single['event'], 'app_open');

    now = const Duration(minutes: 10);
    events
      ..didChangeAppLifecycleState(AppLifecycleState.resumed)
      ..didChangeAppLifecycleState(AppLifecycleState.paused);
    await _idle();
    expect(api.events, hasLength(1));

    now = const Duration(minutes: 45);
    events.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await _idle();
    await flush(events);
    expect(api.events.last, {'event': 'app_open', 'from': 'icon', 'ago': 0});
  });

  test('telefon gecə yatıb: Stopwatch 2 dəqiqə, saat 9 saat; qayıdanda yenidən açılış', () async {
    final events = await started();
    events.didChangeAppLifecycleState(AppLifecycleState.paused);
    await _idle();
    now = const Duration(minutes: 2);
    slept = const Duration(hours: 9) - now;
    events.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await _idle();
    await flush(events);
    expect([for (final e in api.events) e['event']], ['app_open', 'app_open']);
  });

  test('əlaqəni gecə gözləyən hadisə göndərilmir', () async {
    final events = await started();
    api.online = false;
    events.screen(AppScreen.tender);
    await flush(events);
    now = const Duration(minutes: 2);
    slept = const Duration(hours: 9) - now;
    api.online = true;
    events.screen(AppScreen.home);
    await flush(events);
    expect(api.events, [
      {'event': 'app_screen', 'screen': 'home', 'ago': 0},
    ]);
  });

  test('telefonun saatı geri çəkilibsə, Stopwatch sayılır', () async {
    final events = await started();
    now = const Duration(seconds: 40);
    slept = const Duration(hours: -3);
    await flush(events);
    expect(api.events.single['ago'], 40);
  });

  test('hadisələr özü də gedir: hər [every]-dən bir', () async {
    build(every: const Duration(milliseconds: 20)).start();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(api.events.single['event'], 'app_open');
  });

  test('qeydiyyatın addımları: hər biri bir dəfə, hadisələr bağlı olanda da', () async {
    api.on = false;
    final events = await started();
    for (final step in [...RegisterStep.values, RegisterStep.open, RegisterStep.sms]) {
      events.registerStep(step);
    }
    expect(api.steps, ['open', 'contacts', 'voen', 'account', 'sms']);
  });

  test('orijinala keçid: yer ekrandır, mənbə etender və ya başqası; başqa ekranda yazılmır', () async {
    api.on = false;
    final events = await started();
    events.portalClick('https://etender.gov.az/main/competition/detail/1');
    events
      ..screen(AppScreen.home)
      ..portalClick('https://etender.gov.az/main/competition/detail/1')
      ..screen(AppScreen.tender)
      ..portalClick('https://www.etender.gov.az/main/competition/detail/1')
      ..portalClick('')
      ..screen(AppScreen.pastTenders)
      ..portalClick('https://sirket.az/elan/7')
      ..screen(AppScreen.contracts)
      ..portalClick('https://etender.gov.az.example.az/1');
    expect(api.clicks, [
      {'event': 'portal_click', 'place': 'tender', 'source': 'etender'},
      {'event': 'portal_click', 'place': 'past_tenders', 'source': 'external'},
      {'event': 'portal_click', 'place': 'contracts', 'source': 'external'},
    ]);
  });

  test('serverin HTTP kodu Failure-a çatır, müqayisəni dəyişmir', () async {
    final result = await guard<void>(() async => throw ApiError.fromResponse(503, {'detail': 'Texniki iş'}));
    final failure = (result as Err<void>).failure;
    expect(failure.status, 503);
    expect(failure, const Failure(FailureCode.server, 'Texniki iş'));
  });

  group('serverlə', () {
    late _Server server;
    late RemoteAppEventsApi remote;

    setUp(() {
      server = _Server();
      remote = RemoteAppEventsApi(ApiClient(Dio(BaseOptions(baseUrl: 'https://example.test'))..httpClientAdapter = server));
    });

    test('boş 204 və istənilən xəta cavabı: göndərilib; cavab gəlmədisə, yox', () async {
      expect(await remote.send({'events': <Json>[]}), isTrue);
      server.answers['/api/mobile/events'] = (500, '<html>');
      expect(await remote.send({'events': <Json>[]}), isTrue);
      server.online = false;
      expect(await remote.send({'events': <Json>[]}), isFalse);
    });

    test('meta: events, xəta cavabı bağlıdır, cavab gəlmədisə, bilinmir', () async {
      server.answers['/api/mobile/meta'] = (200, {'events': true});
      expect(await remote.enabled(), isTrue);
      server.answers['/api/mobile/meta'] = (200, {'events': false});
      expect(await remote.enabled(), isFalse);
      server.answers['/api/mobile/meta'] = (404, {'detail': 'Not Found'});
      expect(await remote.enabled(), isFalse);
      server.online = false;
      expect(await remote.enabled(), isNull);
    });

    test('qeydiyyatın addımı və orijinala keçid saytın ünvanlarına gedir', () async {
      // Boş 204 JSON deyil: xəta gözlənilir, onu heç kim görmür.
      for (final call in [
        () => remote.registerStep('voen'),
        () => remote.clientEvent({'event': 'portal_click', 'place': 'tender', 'source': 'etender'}),
      ]) {
        await expectLater(call(), throwsA(isA<AppException>()));
      }
      expect([for (final r in server.requests) '${r.method} ${r.path}'], ['POST /api/register-step', 'POST /api/client-event']);
      expect([for (final r in server.requests) server.body(r)], [
        {'form': 'app', 'step': 'voen'},
        {'event': 'portal_click', 'place': 'tender', 'source': 'etender'},
      ]);
    });
  });
}

class _SlowApi implements AppEventsApi {
  _SlowApi(this._answer);

  final Future<bool?> _answer;
  final bodies = <Json>[];

  List<Json> get events => [for (final b in bodies) ...(b['events'] as List).cast<Json>()];

  @override
  Future<bool?> enabled() => _answer;

  @override
  Future<bool> send(Json body) async {
    bodies.add(body);
    return true;
  }

  @override
  Future<void> registerStep(String step) async {}

  @override
  Future<void> clientEvent(Json body) async {}
}

/// Göndərişin cavabı əldə saxlanılır.
class _HeldApi implements AppEventsApi {
  _HeldApi(this._answer);

  final Future<bool> _answer;
  final bodies = <Json>[];

  @override
  Future<bool?> enabled() async => true;

  @override
  Future<bool> send(Json body) {
    bodies.add(body);
    return bodies.length == 1 ? _answer : Future.value(true);
  }

  @override
  Future<void> registerStep(String step) async {}

  @override
  Future<void> clientEvent(Json body) async {}
}
