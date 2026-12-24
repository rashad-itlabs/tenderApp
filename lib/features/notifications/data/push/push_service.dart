import 'dart:async';

import 'package:flutter/foundation.dart';

import '../push_api.dart';
import 'push_messaging.dart';

/// Bu telefonun push-ları: girişdən sonra [start], çıxışdan əvvəl [stop].
abstract interface class PushService {
  /// Push-a toxunuş: tətbiq onun ekranını açır.
  Stream<PushMessage> get taps;

  /// Tətbiq açıq ikən gələn push.
  Stream<PushMessage> get arrivals;

  /// Bağlı tətbiqi açan push; başqa açılışda `null`. Girişdən əvvəl də bilinir.
  Future<PushMessage?> get launch;

  /// İcazəni soruşur, tokeni serverdə qeyd edir, push-ları dinləyir.
  Future<void> start();

  /// Dinləməni dayandırır. [unregister]: server bu telefona daha heç nə göndərməsin
  /// (çıxışda, sessiya hələ açıq ikən).
  Future<void> stop({bool unregister = true});
}

class FirebasePushService implements PushService {
  FirebasePushService(this._messaging, this._api, {this.onPermission});

  /// Çıxışı ləngitməsin.
  static const _removeTimeout = Duration(seconds: 5);

  final PushMessaging _messaging;
  final PushApi _api;

  /// Bildirişlərə icazənin cavabı (tətbiqin hadisələri üçün).
  final void Function(bool granted)? onPermission;
  final _taps = StreamController<PushMessage>.broadcast();
  final _arrivals = StreamController<PushMessage>.broadcast();
  final _subscriptions = <StreamSubscription<Object?>>[];

  bool _launchRead = false;
  String? _token;
  bool _started = false;

  @override
  Stream<PushMessage> get taps => _taps.stream;

  @override
  Stream<PushMessage> get arrivals => _arrivals.stream;

  @override
  late final Future<PushMessage?> launch = _messaging.initial();

  @override
  Future<void> start() async {
    if (_started) return;
    _started = true;
    _subscriptions.addAll([
      _messaging.foreground.listen(_arrivals.add),
      _messaging.opened.listen(_taps.add),
      _messaging.tokenRefresh.listen(_register),
    ]);
    // Bağlı tətbiqi açan push yalnız bir dəfə: yenidən girişdə təkrarlanmasın.
    if (!_launchRead) {
      _launchRead = true;
      if (await launch case final message?) _taps.add(message);
    }
    final granted = await _messaging.requestPermission();
    onPermission?.call(granted);
    if (!granted) return;
    if (await _messaging.token() case final token?) await _register(token);
  }

  Future<void> _register(String token) async {
    if (!_started) return;
    _token = token;
    try {
      await _api.registerDevice(token, _messaging.platform);
    } on Object catch (e) {
      // Server push-ları hələ açmayıb (404) və ya şəbəkə yoxdur: növbəti açılışda yenidən.
      debugPrint('push: register: $e');
    }
  }

  @override
  Future<void> stop({bool unregister = true}) async {
    _started = false;
    for (final s in _subscriptions) {
      await s.cancel();
    }
    _subscriptions.clear();
    final token = _token;
    _token = null;
    if (!unregister || token == null) return;
    try {
      await _api.removeDevice(token).timeout(_removeTimeout);
    } on Object catch (e) {
      debugPrint('push: remove: $e');
    }
  }
}

/// Serversiz nümayiş və testlər üçün: heç nə etmir.
class NoPushService implements PushService {
  const NoPushService();

  @override
  Stream<PushMessage> get taps => const Stream.empty();

  @override
  Stream<PushMessage> get arrivals => const Stream.empty();

  @override
  Future<PushMessage?> get launch async => null;

  @override
  Future<void> start() async {}

  @override
  Future<void> stop({bool unregister = true}) async {}
}
