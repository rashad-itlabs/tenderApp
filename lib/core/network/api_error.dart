import 'package:dio/dio.dart';

import '../errors/failure.dart';
import '../utils/json_x.dart';

/// Dio xətasını tətbiqin [FailureCode] kodlarına çevirir (docs/MOBILE-API.md, §2).
abstract final class ApiError {
  static AppException from(DioException e) => switch (e.type) {
        DioExceptionType.badResponse => fromResponse(e.response?.statusCode ?? 0, e.response?.data),
        DioExceptionType.cancel => const AppException(FailureCode.unknown),
        // JSON oxunmadı: cavab gəlib, amma API-nin cavabı deyil.
        DioExceptionType.unknown when e.error is FormatException => const AppException(FailureCode.server),
        _ => const AppException(FailureCode.network),
      };

  static AppException fromResponse(int status, Object? data) {
    // HTML cavab (Cloudflare, nginx) API-nin öz cavabı deyil.
    if (data is! Json) return AppException(status == 401 ? FailureCode.unauthorized : FailureCode.server, null, null, status);

    final raw = data['message'] ?? data['detail'];
    final message = raw is String && raw.trim().isNotEmpty ? raw.trim() : null;
    final code = switch (status) {
      401 => FailureCode.unauthorized,
      403 when data['pending_deletion'] == true => FailureCode.pendingDeletion,
      403 when data['requires_verification'] == true => FailureCode.verificationRequired,
      403 when data['is_approved'] == false => FailureCode.pendingApproval,
      // Komanda üzvü paket almır: serverin mətni göstərilir.
      403 when data['team_member'] == true => FailureCode.rejected,
      403 => FailureCode.subscriptionRequired,
      404 => FailureCode.notFound,
      429 => FailureCode.rateLimited,
      >= 400 && < 500 => FailureCode.rejected,
      _ => FailureCode.server,
    };
    return AppException(code, message, data, status);
  }
}
