import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/user.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.voen,
    required this.companyName,
    required this.isVerified,
  });

  factory UserModel.fromJson(Json json) => UserModel(
        id: json['id'].toString(),
        fullName: json.text('full_name') ?? '',
        email: json.text('email') ?? '',
        phone: json.text('phone') ?? '',
        voen: json.text('voen') ?? '',
        companyName: json.text('company_name') ?? json.text('voen_official_name') ?? '',
        isVerified: json.flag('is_verified'),
      );

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String voen;
  final String companyName;
  final bool isVerified;

  Json toJson() => {
        'id': id,
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'voen': voen,
        'company_name': companyName,
        'is_verified': isVerified,
      };

  User toEntity() => User(
        id: id,
        fullName: fullName,
        email: email,
        phone: phone,
        voen: voen,
        companyName: companyName,
        isVerified: isVerified,
      );
}

/// `POST /api/auth/mobile/login` və `POST /api/auth/mobile/restore` cavabı.
class AuthResponseModel {
  const AuthResponseModel({required this.token, required this.user, this.message});

  factory AuthResponseModel.fromJson(Json json) => AuthResponseModel(
        token: json['token'] as String,
        user: UserModel.fromJson(json['user'] as Json),
        message: json.text('message'),
      );

  final String token;
  final UserModel user;

  /// Serverin istifadəçi üçün mətni.
  final String? message;
}

class CompanyInfoModel {
  const CompanyInfoModel({required this.voen, required this.name});

  factory CompanyInfoModel.fromJson(Json json) => CompanyInfoModel(
        voen: json.text('voen') ?? '',
        name: json.text('name') ?? '',
      );

  final String voen;
  final String name;

  CompanyInfo toEntity() => CompanyInfo(voen: voen, name: name);
}

/// Qeydiyyatın (`POST /api/auth/register`) və ya təsdiqlənməmiş hesabla giriş
/// cəhdinin (403, `requires_verification`) cavabı.
class RegistrationTicketModel {
  const RegistrationTicketModel({
    required this.email,
    required this.maskedPhone,
    this.smsVerified = false,
    this.emailVerified = false,
    this.otpSeconds = 0,
    this.resendSeconds = 0,
    this.verifyTicket,
  });

  factory RegistrationTicketModel.fromRegister(Json json, {required String email, required String phone}) =>
      RegistrationTicketModel(
        email: json.text('email') ?? email,
        maskedPhone: json.text('masked_phone') ?? Formatters.maskPhone(phone),
        // SMS göndərilməyibsə, kodu dərhal yenidən istəmək olar.
        otpSeconds: json['sms_sent'] == false ? 0 : json.integer('otp_ttl_seconds') ?? 0,
        resendSeconds: json['sms_sent'] == false ? 0 : json.integer('resend_cooldown_seconds') ?? 0,
        verifyTicket: json.text('verify_ticket'),
      );

  factory RegistrationTicketModel.fromLogin(Json json, {required String email}) => RegistrationTicketModel(
        email: json.text('email') ?? email,
        maskedPhone: json.text('masked_phone') ?? '',
        smsVerified: json.flag('sms_verified'),
        emailVerified: json.flag('email_verified'),
        otpSeconds: json.integer('otp_expires_in_seconds') ?? 0,
        resendSeconds: json.integer('resend_wait_seconds') ?? 0,
        verifyTicket: json.text('verify_ticket'),
      );

  final String email;
  final String maskedPhone;
  final bool smsVerified;
  final bool emailVerified;
  final int otpSeconds;
  final int resendSeconds;

  /// `verify_ticket`: təsdiq sorğularının `X-Verify-Ticket` başlığı.
  /// Yalnız yaddaşda saxlanır, ekrana çıxmır.
  final String? verifyTicket;

  RegistrationTicket toEntity() => RegistrationTicket(
        email: email,
        maskedPhone: maskedPhone,
        smsVerified: smsVerified,
        emailVerified: emailVerified,
        otpValidFor: Duration(seconds: otpSeconds),
        resendAfter: Duration(seconds: resendSeconds),
      );
}
