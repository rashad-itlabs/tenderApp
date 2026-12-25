import '../../../../core/result/result.dart';
import '../entities/user.dart';

abstract interface class AuthRepository {
  /// Sessiya dəyişiklikləri (giriş/çıxış, tokenin vaxtının bitməsi).
  Stream<User?> get userChanges;

  User? get currentUser;

  Future<Result<User?>> restoreSession();

  Future<Result<LoginOutcome>> login({required String email, required String password, required bool remember});

  Future<Result<CompanyInfo>> lookupVoen(String voen);

  Future<Result<RegistrationTicket>> register(RegisterParams params);

  Future<Result<void>> verifySms(String email, String code);

  Future<Result<void>> resendSms(String email);

  Future<Result<void>> resendEmail(String email);

  Future<Result<bool>> checkEmailVerified(String email);

  /// Hər iki təsdiq bitdikdən sonra girişi təkrarlayır. `null` — tətbiq yenidən
  /// başladılıb və şifrə yaddaşda yoxdur: istifadəçi özü daxil olmalıdır.
  Future<Result<LoginOutcome?>> completeRegistration(String email);

  /// Profil serverdə dəyişdikdən sonra.
  Future<void> updateUser(User user);

  Future<Result<void>> logout();

  /// Silinmiş hesabı bərpa edir ([PendingDeletion]-dan sonra) və sessiyanı açır.
  /// Nəticə: serverin istifadəçi üçün mətni.
  Future<Result<String?>> restoreAccount();

  /// Hesab silindikdən sonra: server sessiyaları özü bağlayıb, ona heç nə göndərilmir.
  Future<void> forgetAccount();
}
