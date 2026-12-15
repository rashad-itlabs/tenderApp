import '../../../../core/result/result.dart';
import '../entities/user.dart';

abstract interface class AuthRepository {
  /// Sessiya dəyişiklikləri (giriş/çıxış).
  Stream<User?> get userChanges;

  User? get currentUser;

  Future<Result<User?>> restoreSession();

  Future<Result<User>> login({required String email, required String password, required bool remember});

  Future<Result<CompanyInfo>> lookupVoen(String voen);

  Future<Result<RegistrationTicket>> register(RegisterParams params);

  Future<Result<void>> verifySms(String ticketId, String code);

  Future<Result<void>> resendSms(String ticketId);

  Future<Result<void>> resendEmail(String ticketId);

  Future<Result<bool>> checkEmailVerified(String ticketId);

  /// Hər iki təsdiq bitdikdən sonra sessiya açır.
  Future<Result<User>> completeRegistration(String ticketId);

  Future<Result<void>> logout();
}
