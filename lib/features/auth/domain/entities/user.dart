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

  /// Tam formatda: +994501234567
  final String phone;
  final String voen;
  final String companyName;
  final bool isVerified;

  String get initials => Formatters.initials(fullName);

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

/// Qeydiyyatdan sonra təsdiq mərhələsi üçün bilet.
class RegistrationTicket extends Equatable {
  const RegistrationTicket({required this.id, required this.email, required this.phone});

  final String id;
  final String email;
  final String phone;

  @override
  List<Object?> get props => [id, email, phone];
}
