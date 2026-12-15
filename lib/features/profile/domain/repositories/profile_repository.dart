import '../../../../core/result/result.dart';

abstract interface class ProfileRepository {
  /// [phone] tam formatdadır: +994501234567
  Future<Result<void>> update({required String fullName, required String companyName, required String phone});

  /// Bildiriş kanalını yoxlamaq üçün istifadəçinin öz ünvanına məktub.
  Future<Result<void>> sendTestEmail();
}
