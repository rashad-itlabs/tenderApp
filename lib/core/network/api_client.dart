import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../errors/failure.dart';
import '../utils/json_x.dart';
import 'api_error.dart';
import 'auth_interceptor.dart';
import 'token_store.dart';

/// Dio üzərində nazik qat: JSON obyekt qaytarır, bütün xətaları [AppException]-a çevirir.
class ApiClient {
  const ApiClient(this._dio);

  factory ApiClient.create(TokenStore tokens) => ApiClient(
        Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: ApiConfig.connectTimeout,
            receiveTimeout: ApiConfig.receiveTimeout,
            headers: const {'Accept': 'application/json'},
          ),
        )..interceptors.add(AuthInterceptor(tokens)),
      );

  final Dio _dio;

  Future<Json> get(String path, {Map<String, String>? query, Duration? timeout, Map<String, String>? headers}) =>
      _send('GET', path, query: query, timeout: timeout, headers: headers);

  Future<Json> post(String path, {Json? body, Map<String, String>? query, Map<String, String>? headers}) =>
      _send('POST', path, query: query, body: body ?? const {}, headers: headers);

  Future<Json> patch(String path, {required Json body}) => _send('PATCH', path, body: body);

  Future<Json> delete(String path, {Map<String, String>? query}) => _send('DELETE', path, query: query);

  Future<Json> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
    Duration? timeout,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.request<Object?>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method, receiveTimeout: timeout, connectTimeout: timeout, headers: headers),
      );
      final data = response.data;
      if (data is Json) return data;
      throw const AppException(FailureCode.server);
    } on DioException catch (e) {
      throw ApiError.from(e);
    }
  }
}
