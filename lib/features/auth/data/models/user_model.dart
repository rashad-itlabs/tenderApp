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

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'].toString(),
        fullName: json['full_name'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        voen: json['voen'] as String,
        companyName: json['company_name'] as String,
        isVerified: json['is_verified'] as bool? ?? false,
      );

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String voen;
  final String companyName;
  final bool isVerified;

  Map<String, dynamic> toJson() => {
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

/// `POST /auth/login` cavabı.
class AuthResponseModel {
  const AuthResponseModel({required this.token, required this.user});

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) => AuthResponseModel(
        token: json['token'] as String,
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      );

  final String token;
  final UserModel user;

  Map<String, dynamic> toJson() => {'token': token, 'user': user.toJson()};
}

class CompanyInfoModel {
  const CompanyInfoModel({required this.voen, required this.name});

  factory CompanyInfoModel.fromJson(Map<String, dynamic> json) =>
      CompanyInfoModel(voen: json['voen'] as String, name: json['name'] as String);

  final String voen;
  final String name;

  CompanyInfo toEntity() => CompanyInfo(voen: voen, name: name);
}

class RegistrationTicketModel {
  const RegistrationTicketModel({required this.id, required this.email, required this.phone});

  factory RegistrationTicketModel.fromJson(Map<String, dynamic> json) => RegistrationTicketModel(
        id: json['id'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
      );

  final String id;
  final String email;
  final String phone;

  RegistrationTicket toEntity() => RegistrationTicket(id: id, email: email, phone: phone);
}
