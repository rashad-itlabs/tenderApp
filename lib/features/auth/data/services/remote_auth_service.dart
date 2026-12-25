import '../../../../core/config/api_config.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/server_language.dart';
import '../../../../core/utils/json_x.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

class RemoteAuthService implements AuthService {
  const RemoteAuthService(this._api, [this._language]);

  final ApiClient _api;
  final ServerLanguage? _language;

  static const ticketHeader = 'X-Verify-Ticket';

  static Map<String, String>? _ticket(String? ticket) =>
      ticket == null || ticket.isEmpty ? null : {ticketHeader: ticket};

  @override
  Future<AuthResponseModel> login({required String email, required String password}) async {
    try {
      final json = await _api.post(
        '/api/auth/mobile/login',
        query: _language?.query,
        body: {'email': email, 'password': password},
      );
      return AuthResponseModel.fromJson(json);
    } on AppException catch (e) {
      // Girişdə 401 sessiyanın bitməsi yox, yanlış e-poçt və ya şifrədir.
      if (e.code == FailureCode.unauthorized) throw AppException(FailureCode.invalidCredentials, e.message);
      rethrow;
    }
  }

  @override
  Future<UserModel> me() async {
    final json = await _api.get('/api/auth/me', timeout: ApiConfig.restoreTimeout);
    final user = json.object('user');
    // Token keçərsizdirsə, bu ünvan 401 yox, `authenticated: false` qaytarır.
    if (!json.flag('authenticated') || user == null) throw const AppException(FailureCode.unauthorized);
    return UserModel.fromJson(user);
  }

  @override
  Future<CompanyInfoModel> lookupVoen(String voen) async {
    try {
      return CompanyInfoModel.fromJson(await _api.get('/api/voen/verify', query: {'voen': voen}));
    } on AppException catch (e) {
      if (e.data?['code'] == 'not_found') throw AppException(FailureCode.voenNotFound, e.message);
      rethrow;
    }
  }

  @override
  Future<RegistrationTicketModel> register({
    required String fullName,
    required String companyName,
    required String voen,
    required String email,
    required String phone,
    required String password,
  }) async {
    final json = await _api.post('/api/auth/register', body: {
      'full_name': fullName,
      'company_name': companyName,
      'voen': voen,
      'email': email,
      'phone': phone,
      'password': password,
    });
    return RegistrationTicketModel.fromRegister(json, email: email, phone: phone);
  }

  @override
  Future<void> verifySms(String email, String code, {String? ticket}) => _api.post(
        '/api/auth/verify-sms-otp',
        body: {'email': email, 'otp_code': code},
        headers: _ticket(ticket),
      );

  @override
  Future<void> resendSms(String email, {String? ticket}) =>
      _api.post('/api/auth/send-sms-otp', body: {'email': email}, headers: _ticket(ticket));

  @override
  Future<void> resendEmail(String email, {String? ticket}) =>
      _api.post('/api/auth/resend-verification', body: {'email': email}, headers: _ticket(ticket));

  @override
  Future<bool> emailVerified(String email, {String? ticket}) async {
    final json = await _api.get('/api/auth/verification-status', query: {'email': email}, headers: _ticket(ticket));
    return json.flag('email_verified');
  }

  @override
  Future<AuthResponseModel> restoreAccount(String ticket) async => AuthResponseModel.fromJson(
        await _api.post('/api/auth/mobile/restore', query: _language?.query, body: {'restore_ticket': ticket}),
      );

  @override
  Future<void> logout() => _api.post('/api/auth/logout');
}
