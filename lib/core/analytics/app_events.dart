import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../errors/failure.dart';
import '../network/api_client.dart';
import '../storage/local_storage.dart';
import '../utils/json_x.dart';

/// Ekranlar, serverin bildiyi adlarla (docs/MOBILE-API.md, §11). Yeni ekran əvvəl
/// serverin siyahısına əlavə olunur, yoxsa onun hadisələri yazılmır.
enum AppScreen {
  home,
  tenders,
  tender,
  saved,
  categories,
  pastTenders('past_tenders'),
  analytics,
  competitors,
  competitor,
  buyers,
  buyer,
  plans,
  contracts,
  contacts,
  notifications,
  pushSettings('push_settings'),
  pricing,
  checkout,
  payment,
  payments,
  profile,
  profileEdit('profile_edit'),
  faq,
  deleteAccount('delete_account'),
  // Girişdən əvvəl.
  onboarding,
  login,
  register,
  verification;

  const AppScreen([this._key]);

  final String? _key;

  String get key => _key ?? name;
}

/// Nə göstərildi: "paketinizdə yoxdur" və ya günün həddi.
enum StopWhat { contacts, section, price, limit }

/// `GET /api/mobile/meta` → `events` və `POST /api/mobile/events`.
abstract interface class AppEventsApi {
  /// Server hadisələri yazırmı (`app_events` açarı).
  Future<bool> enabled();

  Future<void> send(Json body);
}

class RemoteAppEventsApi implements AppEventsApi {
  const RemoteAppEventsApi(this._api);

  final ApiClient _api;

  @override
  Future<bool> enabled() async => (await _api.get('/api/mobile/meta'))['events'] == true;

  @override
  Future<void> send(Json body) => _api.post('/api/mobile/events', body: body);
}

/// Nümunə rejimi və testlər: heç nə göndərilmir.
class SilentAppEventsApi implements AppEventsApi {
  const SilentAppEventsApi();

  @override
  Future<bool> enabled() async => false;

  @override
  Future<void> send(Json body) async {}
}

class _Event {
  _Event(this.name, this.values, this.at, {this.sent});

  final String name;
  final Map<String, Object> values;

  /// Tətbiqin öz saatı ilə: telefonun saatına baxılmır.
  final Duration at;

  /// Göndəriləndə: yalnız onda yaddaşda qeyd olunur ki, bu artıq deyilib.
  final VoidCallback? sent;
}

/// Tətbiqdəki hərəkətlər (usage events): açılış, ekranlar, bildirişlər, "paketinizdə yoxdur",
/// yüklənmə xətası.
///
/// Server `GET /api/mobile/meta`-da `"events": true` verməyincə heç nə göndərilmir. Hadisələr
/// yaddaşda toplanır, 10 saniyədən bir və tətbiq arxa plana keçəndə gedir; diskə yazılmır.
/// Cavab gözlənilmir, xəta heç kimə göstərilmir və heç nə təkrar göndərilmir.
class AppEvents with WidgetsBindingObserver {
  AppEvents(this._api, this._storage, {String? os, this.every = const Duration(seconds: 10), Duration Function()? clock})
      : os = os ?? (defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android'),
        _now = clock ?? _monotonic();

  static const maxBatch = 30;

  /// Server `ago`-nu 0–3600 saniyə qəbul edir; daha köhnə hadisə göndərilmir.
  static const maxAge = Duration(hours: 1);

  /// Bu qədər arxa planda qalıb qayıdan tətbiq yenidən açılmış sayılır.
  static const awayLimit = Duration(minutes: 30);

  /// Açılışdan bu qədər sonra bildirişə toxunuşdursa, tətbiqi bildiriş açıb.
  static const openedByPush = Duration(seconds: 15);

  /// Açar bilinənə qədər yaddaşda qalan hadisələrin həddi.
  static const maxQueue = 200;

  static const pushKinds = {'tender', 'deadline', 'change', 'plan_end'};

  final AppEventsApi _api;
  final LocalStorage _storage;
  final String os;
  final Duration every;
  final Duration Function() _now;

  static Duration Function() _monotonic() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  final _queue = <_Event>[];
  Timer? _timer;
  bool _started = false;

  /// `null`: server hələ cavab verməyib.
  bool? _on;

  Duration? _away;
  AppScreen? _screen;

  /// Növbəyə düşmüş, hələ göndərilməmiş icazə cavabı.
  String? _asked;

  /// Göstərilən son ekran.
  AppScreen? get screenShown => _screen;

  /// Soyuq açılış: `app_open`, sonra tətbiqin arxa plana keçib-qayıtması izlənir.
  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    _opened();
  }

  void dispose() {
    if (_started) WidgetsBinding.instance.removeObserver(this);
    _started = false;
    _timer?.cancel();
    _timer = null;
    _queue.clear();
  }

  void _opened() {
    _readSwitch();
    final first = _storage.getBool(StorageKeys.appOpened) != true;
    _add(
      'app_open',
      {'from': 'icon', if (first) 'first': 1},
      sent: first ? () => _storage.setBool(StorageKeys.appOpened, value: true).ignore() : null,
    );
  }

  void _readSwitch() {
    _on = null;
    _api.enabled().then((on) => _switched(on: on), onError: (Object _) => _switched(on: false)).ignore();
  }

  void _switched({required bool on}) {
    _on = on;
    if (on) {
      _arm();
    } else {
      _timer?.cancel();
      _timer = null;
      _queue.clear();
      _asked = null;
    }
  }

  /// Ekran göstərildi. Eyni ekran ardıcıl ikinci dəfə yazılmır.
  void screen(AppScreen? screen) {
    if (screen == null || screen == _screen) return;
    _screen = screen;
    _add('app_screen', {'screen': screen.key});
  }

  /// Bildirişə toxunub. Tətbiqi elə bu toxunuş açıbsa, açılış bildirişdən sayılır.
  void pushOpened(String? kind) {
    final now = _now();
    final open = _queue.lastWhereOrNull((e) => e.name == 'app_open');
    if (open != null && now - open.at <= openedByPush) open.values['from'] = 'push';
    if (pushKinds.contains(kind)) _add('app_push_open', {'kind': kind!});
  }

  /// Bildirişlərə icazə. Yalnız cavab dəyişəndə yazılır: ilk dəfə və ya parametrlərdə dəyişiləndə.
  void pushAnswer({required bool granted}) {
    final answer = granted ? 'yes' : 'no';
    if ((_asked ?? _storage.getString(StorageKeys.pushAnswer)) == answer) return;
    _asked = answer;
    _add('app_push_ask', {'answer': answer}, sent: () => _storage.setString(StorageKeys.pushAnswer, answer).ignore());
  }

  /// "Paketinizdə yoxdur" və ya günün həddi göstərildi.
  void stop(StopWhat what) => _add('app_stop', {'what': what.name});

  /// Göstərilən ekran yüklənmədi. Cavabın kodu bilinmirsə (və şəbəkə xətası deyilsə), yazılmır.
  void error(Failure failure) {
    final screen = _screen;
    final Object? code = failure.code == FailureCode.network ? 'net' : failure.status;
    if (screen == null || code == null) return;
    _add('app_error', {'screen': screen.key, 'code': code});
  }

  void _add(String name, Map<String, Object> values, {VoidCallback? sent}) {
    if (_on == false || _queue.length >= maxQueue) return;
    _queue.add(_Event(name, values, _now(), sent: sent));
    _arm();
  }

  void _arm() {
    if (_timer != null || _queue.isEmpty || _on == false) return;
    _timer = Timer(every, () {
      _timer = null;
      flush();
    });
  }

  /// Növbədəkiləri göndərir, bir sorğuda 30-dan çox deyil. Server hələ cavab verməyibsə, gözləyir.
  void flush() {
    if (_on == null) {
      _arm();
      return;
    }
    if (_on == false || _queue.isEmpty) return;
    final now = _now();
    final events = <Json>[];
    for (final e in _queue) {
      final ago = now - e.at;
      if (ago > maxAge) continue;
      events.add({'event': e.name, ...e.values, 'ago': ago.inSeconds});
      e.sent?.call();
    }
    _queue.clear();
    _timer?.cancel();
    _timer = null;
    for (var i = 0; i < events.length; i += maxBatch) {
      final batch = events.sublist(i, min(i + maxBatch, events.length));
      _api.send({'os': os, 'v': AppConstants.appVersion, 'events': batch}).ignore();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _away ??= _now();
        flush();
      case AppLifecycleState.resumed:
        final away = _away;
        _away = null;
        if (away != null && _now() - away >= awayLimit) _opened();
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }
}

extension<T> on List<T> {
  T? lastWhereOrNull(bool Function(T) test) {
    for (var i = length - 1; i >= 0; i--) {
      if (test(this[i])) return this[i];
    }
    return null;
  }
}
