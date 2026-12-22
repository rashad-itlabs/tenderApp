import '../../../../core/result/result.dart';
import '../entities/contact_code.dart';

abstract interface class ProfileRepository {
  /// Nömrə və e-poçt burada dəyişmir: onlar üçün [requestCode] və [confirmCode] var.
  Future<Result<void>> update({required String fullName, required String companyName});

  /// Yeni nömrəyə SMS, yeni ünvana məktubla kod göndərir. Nömrə tam formatdadır: +994501234567
  Future<Result<ContactCode>> requestCode(ContactChannel channel, String to);

  /// Düzgün kod nömrəni və ya ünvanı dəyişir.
  Future<Result<void>> confirmCode(ContactChannel channel, String code);

  /// Bildiriş kanalını yoxlamaq üçün istifadəçinin öz ünvanına məktub.
  Future<Result<void>> sendTestEmail();
}
