import '../models/user_model.dart';

/// Autentifikasiya API-si. Hazırda [MockAuthService] istifadə olunur.
abstract interface class AuthService {
  /// `POST /auth/login`
  Future<AuthResponseModel> login({required String email, required String password});

  /// `GET /auth/me`
  Future<UserModel> me(String token);

  /// `GET /companies/lookup?voen=...` — Vergi bazası.
  Future<CompanyInfoModel> lookupVoen(String voen);

  /// `POST /auth/register`
  Future<RegistrationTicketModel> register(Map<String, dynamic> body);

  /// `POST /auth/register/{ticket}/sms/verify`
  Future<void> verifySms(String ticketId, String code);

  /// `POST /auth/register/{ticket}/sms/resend`
  Future<void> resendSms(String ticketId);

  /// `POST /auth/register/{ticket}/email/resend`
  Future<void> resendEmail(String ticketId);

  /// `GET /auth/register/{ticket}/email/status`
  Future<bool> emailVerified(String ticketId);

  /// `POST /auth/register/{ticket}/complete`
  Future<AuthResponseModel> completeRegistration(String ticketId);

  /// `POST /auth/logout`
  Future<void> logout(String token);
}
