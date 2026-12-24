import 'package:equatable/equatable.dart';

import '../../../../core/utils/formatters.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.voen,
    required this.companyName,
    this.isVerified = true,
  });

  final String id;
  final String fullName;
  final String email;

  /// Serverdə saxlandığı kimi, adətən +994501234567
  final String phone;
  final String voen;
  final String companyName;
  final bool isVerified;

  String get initials => Formatters.initials(fullName);

  User copyWith({String? fullName, String? email, String? phone, String? companyName}) => User(
        id: id,
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        voen: voen,
        companyName: companyName ?? this.companyName,
        isVerified: isVerified,
      );

  @override
  List<Object?> get props => [id, fullName, email, phone, voen, companyName, isVerified];
}

class CompanyInfo extends Equatable {
  const CompanyInfo({required this.voen, required this.name});

  final String voen;
  final String name;

  @override
  List<Object?> get props => [voen, name];
}

class RegisterParams extends Equatable {
  const RegisterParams({
    required this.fullName,
    required this.voen,
    required this.companyName,
    required this.email,
    required this.phone,
    required this.password,
  });

  final String fullName;
  final String voen;
  final String companyName;
  final String email;
  final String phone;
  final String password;

  @override
  List<Object?> get props => [fullName, voen, companyName, email, phone, password];
}

/// Hesabın təsdiq mərhələsi: qeydiyyatdan sonra və ya təsdiqlənməmiş hesabla girişdə açılır.
class RegistrationTicket extends Equatable {
  const RegistrationTicket({
    required this.email,
    required this.maskedPhone,
    this.smsVerified = false,
    this.emailVerified = false,
    this.otpValidFor = Duration.zero,
    this.resendAfter = Duration.zero,
  });

  /// Təsdiq sorğuları hesabı e-poçtla tanıyır.
  final String email;

  /// "+994 (50) ***-**-67"
  final String maskedPhone;
  final bool smsVerified;
  final bool emailVerified;

  /// Göndərilmiş kodun qalan etibarlılıq müddəti; sıfır — aktiv kod yoxdur.
  final Duration otpValidFor;

  /// Yeni kodu nə vaxt istəmək olar.
  final Duration resendAfter;

  @override
  List<Object?> get props => [email, maskedPhone, smsVerified, emailVerified, otpValidFor, resendAfter];
}

/// Düzgün e-poçt və şifrə ilə girişin nəticəsi.
sealed class LoginOutcome extends Equatable {
  const LoginOutcome();

  @override
  List<Object?> get props => [];
}

/// Sessiya açıldı.
final class LoggedIn extends LoginOutcome {
  const LoggedIn(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

/// SMS kodu və ya e-poçt hələ təsdiqlənməyib.
final class NeedsVerification extends LoginOutcome {
  const NeedsVerification(this.ticket);

  final RegistrationTicket ticket;

  @override
  List<Object?> get props => [ticket];
}

/// Təsdiqlər bitib, hesabı tender.az əməkdaşı aktivləşdirməlidir.
final class AwaitingApproval extends LoginOutcome {
  const AwaitingApproval();
}

/// Hesab silinib: 30 gün ərzində bərpa etmək olar. Mətnlər serverindir.
final class PendingDeletion extends LoginOutcome {
  const PendingDeletion({required this.title, required this.message});

  final String title;

  /// Neçə gün qaldığı, silinəcəyi gün və bərpadan sonra nəyin yerində qalacağı.
  final String message;

  @override
  List<Object?> get props => [title, message];
}

/// Hesab indicə silindi: "Hesabınız bağlandı" ekranının mətnləri (serverin cavabından).
class AccountClosed extends Equatable {
  const AccountClosed({required this.message, required this.note});

  final String message;

  /// Məlumatların silinəcəyi gün və o vaxta qədər necə qayıtmaq.
  final String note;

  @override
  List<Object?> get props => [message, note];
}
