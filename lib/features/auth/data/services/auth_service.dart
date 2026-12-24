import '../models/user_model.dart';

/// Autentifikasiya API-si. Sessiya tokenini `AuthInterceptor` əlavə edir.
abstract interface class AuthService {
  /// `POST /api/auth/mobile/login`
  Future<AuthResponseModel> login({required String email, required String password});

  /// `GET /api/auth/me`
  Future<UserModel> me();

  /// `GET /api/voen/verify?voen=...` — Vergi bazası.
  Future<CompanyInfoModel> lookupVoen(String voen);

  /// `POST /api/auth/register`
  Future<RegistrationTicketModel> register({
    required String fullName,
    required String companyName,
    required String voen,
    required String email,
    required String phone,
    required String password,
  });

  // [ticket]: cavabdakı `verify_ticket`, `X-Verify-Ticket` başlığı ilə gedir.

  /// `POST /api/auth/verify-sms-otp`
  Future<void> verifySms(String email, String code, {String? ticket});

  /// `POST /api/auth/send-sms-otp`
  Future<void> resendSms(String email, {String? ticket});

  /// `POST /api/auth/resend-verification`
  Future<void> resendEmail(String email, {String? ticket});

  /// `GET /api/auth/verification-status?email=...`
  Future<bool> emailVerified(String email, {String? ticket});

  /// `POST /api/auth/mobile/restore`: silinmiş hesabı girişin 403 cavabındakı biletlə yenidən açır.
  Future<AuthResponseModel> restoreAccount(String ticket);

  /// `POST /api/auth/logout`
  Future<void> logout();
}
