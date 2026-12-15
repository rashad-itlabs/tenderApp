import 'package:equatable/equatable.dart';

/// "Sənəd hazırlığında kömək" müraciəti.
class HelpRequest extends Equatable {
  const HelpRequest({
    required this.tenderId,
    required this.fullName,
    required this.companyName,
    required this.email,
    required this.phone,
    required this.note,
  });

  final String tenderId;
  final String fullName;
  final String companyName;
  final String email;
  final String phone;
  final String note;

  @override
  List<Object?> get props => [tenderId, fullName, companyName, email, phone, note];
}
