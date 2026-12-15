import 'package:equatable/equatable.dart';

/// Xətanın növü. UI bunu lokallaşdırılmış mətnə çevirir.
enum FailureCode {
  network,
  server,
  unauthorized,
  notFound,
  invalidCredentials,
  emailTaken,
  voenNotFound,
  otpInvalid,
  otpExpired,
  paymentDeclined,
  unknown,
}

/// Data qatının (service) atdığı istisna.
class AppException implements Exception {
  const AppException(this.code, [this.message]);

  final FailureCode code;
  final String? message;

  @override
  String toString() => 'AppException(${code.name}${message == null ? '' : ': $message'})';
}

/// Repository-nin presentation qatına qaytardığı xəta.
class Failure extends Equatable {
  const Failure(this.code, [this.message]);

  final FailureCode code;
  final String? message;

  @override
  List<Object?> get props => [code, message];
}
