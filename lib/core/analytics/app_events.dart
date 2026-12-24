import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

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
  // Girişdən əvvəl.
  language,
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

/// Qeydiyyatın addımları: forma ekrandadır; e-poçt və telefon yazılıb; VÖEN tapılıb; hesab
/// yaranıb; SMS kodu düzdür.
enum RegisterStep { open, contacts, voen, account, sms }

/// Tətbiqin versiyası `pubspec.yaml`-dakı kimi (`1.0.2+15`): fayl tətbiqə aktiv kimi yığılır.
Future<String?> pubspecVersion([AssetBundle? bundle]) async {
  final text = await (bundle ?? rootBundle).loadString('pubspec.yaml', cache: false);
  return RegExp(r'^version:\s*(\S+)', multiLine: true).firstMatch(text)?.group(1);
}

/// `GET /api/mobile/meta` → `events` və `POST /api/mobile/events`.
abstract interface class AppEventsApi {
  /// Server hadisələri yazırmı (`app_events` açarı). `null`: cavab gəlmədi (əlaqə yoxdur).
  Future<bool?> enabled();

  /// `true`: server cavab verdi (həmişə 204, xətada da); `false`: cavab gəlmədi.
  Future<bool> send(Json body);

  /// `POST /api/register-step`, `form: "app"`.
  Future<void> registerStep(String step);

  /// `POST /api/client-event`.
  Future<void> clientEvent(Json body);
}

class RemoteAppEventsApi implements AppEventsApi {
  const RemoteAppEventsApi(this._api);

  final ApiClient _api;

  @override
  Future<bool?> enabled() async {
    try {
      return (await _api.get('/api/mobile/meta'))['events'] == true;
    } on AppException catch (e) {
      return e.code == FailureCode.network ? null : false;
    }
  }

  @override
  Future<bool> send(Json body) async {
    try {
      await _api.post('/api/mobile/events', body: body);
    } on AppException catch (e) {
      // Boş 204 də bura düşür (JSON deyil): server cavab verib.
      return e.code != FailureCode.network;
    }
    return true;
  }

  @override
  Future<void> registerStep(String step) => _api.post('/api/register-step', body: {'form': 'app', 'step': step});

  @override
  Future<void> clientEvent(Json body) => _api.post('/api/client-event', body: body);
}

/// Nümunə rejimi və testlər: heç nə göndərilmir.
class SilentAppEventsApi implements AppEventsApi {
  const SilentAppEventsApi();

  @override
  Future<bool?> enabled() async => false;

  @override
  Future<bool> send(Json body) async => true;

  @override
  Future<void> registerStep(String step) async {}

  @override
  Future<void> clientEvent(Json body) async {}
}

/// An iki saatla: tətbiqin saatı (Stopwatch) telefon yatanda dayanır, telefonun saatı
/// dayanmır, amma dəyişdirilə bilər. Serverə yalnız fərq (`ago`) gedir.
typedef _Moment = ({Duration watch, DateTime wall});

class _Event {
  _Event(this.name, this.values, this.at, {this.sent});

  final String name;
  final Map<String, Object> values;
  final _Moment at;

  /// Server cavab verəndə: yalnız onda yaddaşda qeyd olunur ki, bu artıq deyilib.
  final VoidCallback? sent;
}

/// Tətbiqdəki hərəkətlər (usage events): açılış, ekranlar, bildirişlər, "paketinizdə yoxdur",
/// yüklənmə xətası.
///
/// Server `GET /api/mobile/meta`-da `"events": true` verməyincə bunlar nə toplanır, nə
/// göndərilir. Açılış `meta`-nın cavabı ilə, ilk ekran görünən kimi gedir: tətbiq bir neçə saniyəyə
/// bağlana bilər. Qalanları yaddaşda toplanır, 10 saniyədən bir və tətbiq arxa plana keçəndə gedir;
/// diskə yazılmır. Server cavab veribsə (həmişə 204), göndərilmiş sayılır və təkrar getmir.
/// Cavab gəlməyibsə (əlaqə yoxdur), son 30 hadisə yaddaşda qalır və əlaqə qayıdanda gedir;
/// `ago` hadisənin anından sayılır, telefonun yatdığı vaxt da; bir saatdan köhnəsi atılır.
///
/// Qeydiyyatın addımları ([registerStep]) və elanın orijinalına keçid ([portalClick]) saytın
/// ünvanlarına dərhal gedir, `meta`-dan asılı deyil. Xəta heç kimə göstərilmir.
class AppEvents with WidgetsBindingObserver {
  AppEvents(
    this._api,
    this._storage, {
    String? os,
    this.every = const Duration(seconds: 10),
    Duration Function()? clock,
    DateTime Function()? wall,
    Future<String?> Function()? version,
  })  : os = os ?? (defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android'),
        _now = clock ?? _monotonic(),
        _wall = wall ?? DateTime.now,
        _readVersion = version ?? pubspecVersion;

  /// Bir sorğuda ən çox bu qədər; cavab gəlməyəndə də yaddaşda bu qədər, sonuncular qalır.
  static const maxQueue = 30;

  /// Server `ago`-nu 0–3600 saniyə qəbul edir; daha köhnə hadisə göndərilmir.
  static const maxAge = Duration(hours: 1);

  /// Bu qədər arxa planda qalıb qayıdan tətbiq yenidən açılmış sayılır.
  static const awayLimit = Duration(minutes: 30);

  /// Açılışdan bu qədər sonra bildirişə toxunuşdursa, tətbiqi bildiriş açıb.
  static const openedByPush = Duration(seconds: 15);

  /// Bildirişin açıb-açmadığı bu müddətə bilinmirsə, açılış nişandan sayılır.
  static const launchWait = Duration(seconds: 3);

  static const pushKinds = {'tender', 'deadline', 'change', 'plan_end'};

  /// Elanın orijinalını açan ekranlar: `portal_click`-in yeri ekranın adıdır.
  static const portalScreens = {
    AppScreen.tender,
    AppScreen.pastTenders,
    AppScreen.competitor,
    AppScreen.buyer,
    AppScreen.plans,
    AppScreen.contracts,
  };

  final AppEventsApi _api;
  final LocalStorage _storage;
  final String os;
  final Duration every;
  final Duration Function() _now;
  final DateTime Function() _wall;
  final Future<String?> Function() _readVersion;

  static Duration Function() _monotonic() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  _Moment _moment() => (watch: _now(), wall: _wall());

  /// O andan bəri: iki saatın böyük fərqi. Telefonun saatı geri çəkilibsə, onun fərqi sayılmır;
  /// irəli çəkilibsə, əlavə açılış və ya atılan hadisə ola bilər.
  Duration _since(_Moment at) {
    final watch = _now() - at.watch;
    final wall = _wall().difference(at.wall);
    return wall > watch ? wall : watch;
  }

  final _queue = <_Event>[];
  Timer? _timer;
  bool _started = false;

  /// Serverin cavabı: `null` — hələ yoxdur (soruşulur və ya əlaqə yoxdur).
  bool? _switch;
  bool _asking = false;

  /// Hadisədəki versiya; oxunmadısa, heç nə göndərilmir.
  String? _version;
  bool _versionRead = false;

  /// Tətbiqi bildirişin açıb-açmadığı bilinir.
  bool _launchRead = false;

  /// Göndərilən sorğunun cavabı gözlənilir.
  bool _sending = false;

  /// Cavab gözlənilərkən yenə göndəriş istənilib: qalanlar cavabdan sonra gedir.
  bool _again = false;

  _Moment? _away;
  AppScreen? _screen;

  /// Növbəyə düşmüş, hələ göndərilməmiş icazə cavabı.
  String? _asked;

  /// Bu açılışda deyilmiş qeydiyyat addımları.
  final _steps = <RegisterStep>{};

  /// Göstərilən son ekran.
  AppScreen? get screenShown => _screen;

  /// `false`: nə toplanır, nə göndərilir; `null`: hələ bilinmir, hadisələr gözləyir.
  bool? get _on {
    if (_switch == false || (_versionRead && _version == null)) return false;
    return _switch == true && _versionRead && _launchRead ? true : null;
  }

  /// Soyuq açılış: `app_open`, sonra tətbiqin arxa plana keçib-qayıtması izlənir. [byPush]:
  /// bağlı tətbiqi bildiriş açıb. Bu bilinməmiş heç nə göndərilmir.
  void start({Future<bool>? byPush}) {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    if (!_versionRead) {
      _readVersion().then(_versionKnown, onError: (Object _) => _versionKnown(null)).ignore();
    }
    if (byPush == null) {
      _launchRead = true;
    } else if (!_launchRead) {
      byPush
          .timeout(launchWait, onTimeout: () => false)
          .then(_launchKnown, onError: (Object _) => _launchKnown(false))
          .ignore();
    }
    _opened();
  }

  void dispose() {
    if (_started) WidgetsBinding.instance.removeObserver(this);
    _started = false;
    _timer?.cancel();
    _timer = null;
    _queue.clear();
  }

  void _versionKnown(String? version) {
    _version = version;
    _versionRead = true;
    _changed();
  }

  void _launchKnown(bool byPush) {
    _launchRead = true;
    if (byPush) _fromPush();
    _changed();
  }

  void _opened() {
    _switch = null;
    _ask();
    final first = _storage.getBool(StorageKeys.appOpened) != true;
    _add(
      'app_open',
      {'from': 'icon', if (first) 'first': 1},
      sent: first ? () => _storage.setBool(StorageKeys.appOpened, value: true).ignore() : null,
    );
  }

  /// `meta`-nı soruşur; cavab gəlmədisə, növbəti göndərişdə yenə.
  void _ask() {
    if (_asking) return;
    _asking = true;
    _api.enabled().then(_answered, onError: (Object _) => _answered(false)).ignore();
  }

  void _answered(bool? on) {
    _asking = false;
    if (on != null) _switch = on;
    _changed();
  }

  void _changed() {
    if (_on == false) {
      _timer?.cancel();
      _timer = null;
      _queue.clear();
      _asked = null;
    } else if (_on == true) {
      flush();
    } else {
      _arm();
    }
  }

  /// Ekran göstərildi. Eyni ekran ardıcıl ikinci dəfə yazılmır.
  void screen(AppScreen? screen) {
    if (screen == null || screen == _screen) return;
    final first = _screen == null;
    _screen = screen;
    _add('app_screen', {'screen': screen.key});
    if (first && _on == true) flush();
  }

  /// Bildirişə toxunub. Tətbiqi elə bu toxunuş açıbsa, açılış bildirişdən sayılır.
  void pushOpened(String? kind) {
    _fromPush();
    if (pushKinds.contains(kind)) _add('app_push_open', {'kind': kind!});
  }

  void _fromPush() {
    final open = _queue.lastWhereOrNull((e) => e.name == 'app_open');
    if (open != null && _since(open.at) <= openedByPush) open.values['from'] = 'push';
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

  /// Qeydiyyatın addımı: hər addım bir dəfə. Sessiya lazım deyil.
  void registerStep(RegisterStep step) {
    if (_steps.add(step)) _api.registerStep(step.name).ignore();
  }

  /// Müştəri elanın orijinalını açır (`portal_click`). Yer göstərilən ekrandır; başqa ekranda
  /// yazılmır.
  void portalClick(String url) {
    final screen = _screen;
    final uri = Uri.tryParse(url);
    if (screen == null || !portalScreens.contains(screen) || uri == null || !uri.hasScheme) return;
    final etender = uri.host == 'etender.gov.az' || uri.host.endsWith('.etender.gov.az');
    _api.clientEvent({
      'event': 'portal_click',
      'place': screen.key,
      'source': etender ? 'etender' : 'external',
    }).ignore();
  }

  void _add(String name, Map<String, Object> values, {VoidCallback? sent}) {
    if (_on == false) return;
    _queue.add(_Event(name, values, _moment(), sent: sent));
    _trim();
    _arm();
  }

  /// Köhnələr atılır: yaddaşda son [maxQueue] hadisə qalır.
  void _trim() {
    if (_queue.length > maxQueue) _queue.removeRange(0, _queue.length - maxQueue);
  }

  void _arm() {
    if (_timer != null || _queue.isEmpty || _on == false || !_started) return;
    _timer = Timer(every, () {
      _timer = null;
      flush();
    });
  }

  /// Növbədəkiləri bir sorğuda göndərir. Server hələ cavab verməyibsə və ya əvvəlki sorğunun
  /// cavabı gözlənilirsə, cavab gələn kimi gedir.
  void flush() {
    if (_on == false || _queue.isEmpty) return;
    if (_on == null || _sending) {
      if (_switch == null) _ask();
      _again = _sending;
      _arm();
      return;
    }
    final ages = {for (final e in _queue) e: _since(e.at)};
    _queue.removeWhere((e) => ages[e]! > maxAge);
    if (_queue.isEmpty) return;
    final batch = List.of(_queue);
    _queue.clear();
    _timer?.cancel();
    _timer = null;
    _sending = true;
    final body = {
      'os': os,
      'v': _version,
      'events': [for (final e in batch) {'event': e.name, ...e.values, 'ago': ages[e]!.inSeconds}],
    };
    _api
        .send(body)
        .then((answered) => _sent(batch, answered: answered), onError: (Object _) => _sent(batch, answered: true))
        .ignore();
  }

  void _sent(List<_Event> batch, {required bool answered}) {
    _sending = false;
    final again = _again;
    _again = false;
    if (answered) {
      for (final e in batch) {
        e.sent?.call();
      }
      if (again) flush();
    } else if (_on != false) {
      // Əlaqə yoxdur: hadisələr yaddaşa qayıdır, yeniləri onlardan sonra.
      _queue.insertAll(0, batch);
      _trim();
    }
    _arm();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _away ??= _moment();
        flush();
      case AppLifecycleState.resumed:
        final away = _away;
        _away = null;
        if (away != null && _since(away) >= awayLimit) {
          _opened();
        } else {
          // Əlaqə bu arada qayıda bilərdi.
          flush();
        }
      case AppLifecycleState.inactive:
        // Bağlanan tətbiq əvvəlcə bura düşür, arxa plan və son isə bir-birinin ardınca gələ bilər.
        flush();
      case AppLifecycleState.detached:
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
