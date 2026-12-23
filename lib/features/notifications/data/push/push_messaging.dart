import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Gələn push: başlığı, mətni və serverin `data`-sı (docs/MOBILE-API.md, §9).
class PushMessage {
  const PushMessage({this.title, this.body, this.data = const {}});

  final String? title;
  final String? body;

  /// `id`, `kind`, `tender_id`, `url`, `count`: hamısı mətndir.
  final Map<String, String> data;
}

/// Telefonun push sistemi. Testlərdə saxtası işləyir.
abstract interface class PushMessaging {
  /// `android` və ya `ios`.
  String get platform;

  /// İcazəni soruşur (iOS, Android 13+). Nəticə: push göstərilə bilər.
  Future<bool> requestPermission();

  /// Firebase-in bu telefona verdiyi token; alınmadısa `null`.
  Future<String?> token();

  Stream<String> get tokenRefresh;

  /// Tətbiq açıq ikən gələnlər: sistem onları göstərmir.
  Stream<PushMessage> get foreground;

  /// Arxa fonda olan tətbiqi açan toxunuşlar.
  Stream<PushMessage> get opened;

  /// Bağlı tətbiqi açan toxunuş, bir dəfə.
  Future<PushMessage?> initial();
}

/// Firebase Cloud Messaging.
class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging();

  /// iOS-da token APNs-in tokenindən sonra gəlir; simulyatorda heç gəlmir.
  static const _apnsTries = 5;
  static const _apnsWait = Duration(seconds: 2);

  FirebaseMessaging get _fcm => FirebaseMessaging.instance;

  @override
  String get platform => Platform.isIOS ? 'ios' : 'android';

  @override
  Future<bool> requestPermission() async {
    try {
      final settings = await _fcm.requestPermission();
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } on Object catch (e) {
      debugPrint('push: permission: $e');
      return false;
    }
  }

  @override
  Future<String?> token() async {
    try {
      if (Platform.isIOS) {
        for (var i = 0; i < _apnsTries && await _fcm.getAPNSToken() == null; i++) {
          await Future<void>.delayed(_apnsWait);
        }
        if (await _fcm.getAPNSToken() == null) return null;
      }
      // Server HTTP v1-in `message.token`-inə göndərir: bu, qeydiyyat tokenidir.
      // register()/onRegistered isə Installation ID verir, server onu tanımır.
      // ignore: deprecated_member_use
      return await _fcm.getToken();
    } on Object catch (e) {
      debugPrint('push: token: $e');
      return null;
    }
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get tokenRefresh => _fcm.onTokenRefresh;

  @override
  Stream<PushMessage> get foreground => FirebaseMessaging.onMessage.map(_message);

  @override
  Stream<PushMessage> get opened => FirebaseMessaging.onMessageOpenedApp.map(_message);

  @override
  Future<PushMessage?> initial() async {
    try {
      final message = await _fcm.getInitialMessage();
      return message == null ? null : _message(message);
    } on Object catch (e) {
      debugPrint('push: initial: $e');
      return null;
    }
  }

  static PushMessage _message(RemoteMessage m) => PushMessage(
        title: m.notification?.title,
        body: m.notification?.body,
        data: {for (final e in m.data.entries) e.key: '${e.value ?? ''}'},
      );
}
