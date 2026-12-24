import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tender/core/analytics/app_events.dart';
import 'package:tender/core/constants/app_constants.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/network/api_error.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/core/storage/local_storage.dart';
import 'package:tender/core/utils/json_x.dart';

/// Uydurma server: açarın cavabı və gələn sorğular.
class _Api implements AppEventsApi {
  bool on = true;
  Object? error;
  final bodies = <Json>[];

  List<Json> get events => [for (final b in bodies) ...(b['events'] as List).cast<Json>()];

  @override
  Future<bool> enabled() async {
    if (error case final e?) throw e;
    return on;
  }

  @override
  Future<void> send(Json body) async => bodies.add(body);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LocalStorage storage;
  late _Api api;
  var now = Duration.zero;
  final made = <AppEvents>[];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = LocalStorage(await SharedPreferences.getInstance());
    api = _Api();
    now = Duration.zero;
  });

  tearDown(() {
    for (final e in made) {
      e.dispose();
    }
    made.clear();
  });

  AppEvents build({Duration every = const Duration(hours: 1)}) {
    final events = AppEvents(api, storage, os: 'android', every: every, clock: () => now);
    made.add(events);
    return events;
  }

  Future<AppEvents> started() async {
    final events = build()..start();
    await Future<void>.delayed(Duration.zero);
    return events;
  }

  test('ilk açılış: app_open first = 1, os və versiya ilə; ikinci açılışda first yoxdur', () async {
    (await started()).flush();
    expect(api.bodies.single['os'], 'android');
    expect(api.bodies.single['v'], AppConstants.appVersion);
    expect(api.events.single, {'event': 'app_open', 'from': 'icon', 'first': 1, 'ago': 0});

    api.bodies.clear();
    (await started()).flush();
    expect(api.events.single, {'event': 'app_open', 'from': 'icon', 'ago': 0});
  });

  test('server "events": false verəndə heç nə göndərilmir, ilk açılış da sonraya qalır', () async {
    api.on = false;
    final events = await started();
    events
      ..screen(AppScreen.home)
      ..stop(StopWhat.contacts)
      ..flush();
    expect(api.bodies, isEmpty);

    api.on = true;
    (await started()).flush();
    expect(api.events.single['first'], 1);
  });

  test('meta oxunmasa, açar bağlı sayılır', () async {
    api.error = Exception('şəbəkə yoxdur');
    final events = await started();
    events
      ..screen(AppScreen.home)
      ..flush();
    expect(api.bodies, isEmpty);
  });

  test('server cavab verənə qədər hadisələr yaddaşda gözləyir', () async {
    final answer = Completer<bool>();
    final slow = _SlowApi(answer.future);
    final events = AppEvents(slow, storage, os: 'ios', clock: () => now)..start();
    made.add(events);
    events
      ..screen(AppScreen.login)
      ..flush();
    expect(slow.bodies, isEmpty);
    answer.complete(true);
    await Future<void>.delayed(Duration.zero);
    events.flush();
    expect([for (final e in slow.events) e['event']], ['app_open', 'app_screen']);
  });

  test('ekran: serverin adı ilə, eyni ekran ardıcıl iki dəfə yazılmır', () async {
    final events = await started();
    events
      ..screen(AppScreen.pastTenders)
      ..screen(AppScreen.pastTenders)
      ..screen(null)
      ..screen(AppScreen.profileEdit)
      ..flush();
    expect([for (final e in api.events.skip(1)) e['screen']], ['past_tenders', 'profile_edit']);
  });

  test('açılışdan dərhal sonra bildirişə toxunuş: açılış bildirişdəndir; tanınmayan növ yazılmır', () async {
    final events = await started();
    now = const Duration(seconds: 3);
    events
      ..pushOpened('deadline')
      ..pushOpened('promo')
      ..flush();
    expect(api.events.first['from'], 'push');
    expect([for (final e in api.events.skip(1)) e], [
      {'event': 'app_push_open', 'kind': 'deadline', 'ago': 0},
    ]);
  });

  test('açılışdan çox sonra toxunuş açılışı dəyişmir', () async {
    final events = await started();
    now = const Duration(seconds: 40);
    events
      ..pushOpened('tender')
      ..flush();
    expect(api.events.first['from'], 'icon');
    expect(api.events.first['ago'], 40);
  });

  test('bildirişlərə icazə yalnız cavab dəyişəndə yazılır, yaddaşa göndəriləndə düşür', () async {
    var events = await started();
    events
      ..pushAnswer(granted: true)
      ..pushAnswer(granted: true);
    expect(storage.getString(StorageKeys.pushAnswer), isNull);
    events.flush();
    expect(api.events.where((e) => e['event'] == 'app_push_ask').toList(), [
      {'event': 'app_push_ask', 'answer': 'yes', 'ago': 0},
    ]);

    api.bodies.clear();
    events = await started();
    events
      ..pushAnswer(granted: true)
      ..pushAnswer(granted: false)
      ..flush();
    expect([for (final e in api.events.where((e) => e['event'] == 'app_push_ask')) e['answer']], ['no']);
  });

  test('yüklənmə xətası: ekran və kod; şəbəkə yoxdursa "net"; kod bilinmirsə yazılmır', () async {
    final events = await started();
    events
      ..error(const Failure(FailureCode.server, null, 502))
      ..screen(AppScreen.tenders)
      ..error(const Failure(FailureCode.server, null, 502))
      ..error(const Failure(FailureCode.network))
      ..error(const Failure(FailureCode.unknown))
      ..flush();
    expect([for (final e in api.events.where((e) => e['event'] == 'app_error')) e], [
      {'event': 'app_error', 'screen': 'tenders', 'code': 502, 'ago': 0},
      {'event': 'app_error', 'screen': 'tenders', 'code': 'net', 'ago': 0},
    ]);
  });

  test('bir sorğuda 30-dan çox hadisə getmir; bir saatdan köhnəsi atılır', () async {
    final events = await started();
    now = const Duration(hours: 2);
    for (var i = 0; i < 65; i++) {
      events.stop(StopWhat.limit);
    }
    events.flush();
    expect([for (final b in api.bodies) (b['events'] as List).length], [30, 30, 5]);
    expect(api.events.any((e) => e['event'] == 'app_open'), isFalse);
  });

  test('arxa plana keçəndə göndərilir; 30 dəqiqədən sonra qayıdanda yenidən açılış', () async {
    final events = await started();
    events.didChangeAppLifecycleState(AppLifecycleState.paused);
    expect(api.events.single['event'], 'app_open');

    now = const Duration(minutes: 10);
    events
      ..didChangeAppLifecycleState(AppLifecycleState.resumed)
      ..didChangeAppLifecycleState(AppLifecycleState.paused);
    expect(api.events, hasLength(1));

    now = const Duration(minutes: 45);
    events.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);
    events.flush();
    expect(api.events.last, {'event': 'app_open', 'from': 'icon', 'ago': 0});
  });

  test('hadisələr özü də gedir: hər [every]-dən bir', () async {
    build(every: const Duration(milliseconds: 20)).start();
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(api.events.single['event'], 'app_open');
  });

  test('serverin HTTP kodu Failure-a çatır, müqayisəni dəyişmir', () async {
    final result = await guard<void>(() async => throw ApiError.fromResponse(503, {'detail': 'Texniki iş'}));
    final failure = (result as Err<void>).failure;
    expect(failure.status, 503);
    expect(failure, const Failure(FailureCode.server, 'Texniki iş'));
  });

  test('versiya pubspec.yaml-dakı ilə eynidir', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(line.substring('version:'.length).trim().split('+').first, AppConstants.appVersion);
  });
}

class _SlowApi implements AppEventsApi {
  _SlowApi(this._answer);

  final Future<bool> _answer;
  final bodies = <Json>[];

  List<Json> get events => [for (final b in bodies) ...(b['events'] as List).cast<Json>()];

  @override
  Future<bool> enabled() => _answer;

  @override
  Future<void> send(Json body) async => bodies.add(body);
}
