import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Sessiya tokeni: iOS-da Keychain, Android-də Keystore ilə şifrələnmiş saxlanc.
class TokenStore {
  TokenStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
            );

  static const key = 'auth.token';

  final FlutterSecureStorage _storage;
  final _expired = StreamController<void>.broadcast();

  String? _token;
  bool _loaded = false;

  /// Server tokeni qəbul etmədi (401): sessiya bağlanmalıdır.
  Stream<void> get expired => _expired.stream;

  Future<String?> read() async {
    if (!_loaded) {
      final stored = await _readStored();
      // Oxuma gedərkən giriş edilibsə, yeni token saxlanılır.
      if (!_loaded) {
        _token = stored;
        _loaded = true;
      }
    }
    return _token;
  }

  Future<String?> _readStored() async {
    try {
      return await _storage.read(key: key);
    } on PlatformException {
      // Şifrələmə açarı itib (məs. telefon ehtiyat nüsxədən bərpa olunub): yenidən giriş lazımdır.
      return null;
    }
  }

  /// [persist] `false` olduqda token yalnız tətbiq bağlananadək yaddaşda qalır.
  Future<void> save(String token, {required bool persist}) async {
    _token = token;
    _loaded = true;
    if (persist) {
      await _storage.write(key: key, value: token);
    } else {
      await _storage.delete(key: key);
    }
  }

  Future<void> clear() async {
    _token = null;
    _loaded = true;
    await _storage.delete(key: key);
  }

  /// [token] hələ də cari tokendirsə, onu silir və [expired] siqnalı verir.
  /// Köhnə sorğunun gecikmiş 401 cavabı yeni sessiyanı bağlamır.
  Future<void> expire(String token) async {
    if (_token != token) return;
    await clear();
    _expired.add(null);
  }
}
