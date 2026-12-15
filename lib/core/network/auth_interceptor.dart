import 'package:dio/dio.dart';

import 'token_store.dart';

/// Hər sorğuya `Authorization: Bearer` əlavə edir, 401 cavabında sessiyanı bağlayır.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokens);

  static const _tokenKey = 'auth.token';

  final TokenStore _tokens;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _tokens.read();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
      options.extra[_tokenKey] = token;
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final token = err.requestOptions.extra[_tokenKey] as String?;
    try {
      if (err.response?.statusCode == 401 && token != null) await _tokens.expire(token);
    } finally {
      handler.next(err);
    }
  }
}
