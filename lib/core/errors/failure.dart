import 'package:equatable/equatable.dart';

/// Xətanın növü. UI bunu lokallaşdırılmış mətnə çevirir.
enum FailureCode {
  network,
  server,
  unauthorized,
  notFound,
  invalidCredentials,

  /// E-poçt linki və ya SMS kodu hələ təsdiqlənməyib ([AppException.data] — vəziyyət).
  verificationRequired,

  /// Təsdiqlər bitib, hesab əməkdaş yoxlamasını gözləyir.
  pendingApproval,

  /// Müştəri hesabı silib, 30 gün ərzində bərpa edə bilər ([AppException.data] — bilet və mətn).
  pendingDeletion,

  /// Məlumat aktiv paket tələb edir.
  subscriptionRequired,

  /// Server sorğunu əsaslandırılmış şəkildə rədd etdi; səbəb [Failure.message]-dədir.
  rejected,
  rateLimited,
  voenNotFound,
  otpInvalid,
  otpExpired,

  /// Kod çox dəfə səhv yazılıb, artıq keçərli deyil.
  otpAttempts,
  paymentDeclined,
  unknown,
}

/// Data qatının (service) atdığı istisna.
class AppException implements Exception {
  const AppException(this.code, [this.message, this.data, this.status]);

  final FailureCode code;

  /// Serverin istifadəçi üçün mətni (Azərbaycan dilində).
  final String? message;

  /// Xəta cavabının gövdəsi.
  final Map<String, dynamic>? data;

  /// Serverin HTTP kodu; cavab gəlməyibsə, `null`.
  final int? status;

  @override
  String toString() => 'AppException(${code.name}${message == null ? '' : ': $message'})';
}

/// Repository-nin presentation qatına qaytardığı xəta.
class Failure extends Equatable {
  const Failure(this.code, [this.message, this.status]);

  final FailureCode code;
  final String? message;

  /// Serverin HTTP kodu, yalnız tətbiqin hadisələri üçün (`app_error`): müqayisədə iştirak etmir.
  final int? status;

  @override
  List<Object?> get props => [code, message];
}
