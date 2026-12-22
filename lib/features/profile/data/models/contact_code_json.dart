import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/contact_code.dart';

/// Nömrə və e-poçt dəyişikliyinin cavabları (docs/MOBILE-API.md, «Changing the phone number»,
/// «Changing the e-mail»).
abstract final class ContactCodeJson {
  static ContactCode sent(Json json, ContactChannel channel, {required String to}) => ContactCode(
        channel: channel,
        to: json.text(channel.key) ?? to,
        validFor: _seconds(json, 'otp_ttl_seconds') ?? AppConstants.otpLifetime,
        resendAfter: _seconds(json, 'resend_cooldown_seconds') ?? AppConstants.otpResendCooldown,
      );

  /// Köhnəlmiş kodun ayrıca növü var: ondan sonra yalnız yeni kod kömək edir.
  static AppException refusal(AppException e) => switch (e.data?.text('code')) {
        'expired' => AppException(FailureCode.otpExpired, e.message, e.data),
        'max_attempts' => AppException(FailureCode.otpAttempts, e.message, e.data),
        _ => e,
      };

  static Duration? _seconds(Json json, String key) => switch (json.integer(key)) {
        final value? => Duration(seconds: value),
        null => null,
      };
}
