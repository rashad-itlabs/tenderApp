import 'package:equatable/equatable.dart';

/// Hesabın SMS və ya məktubla təsdiqlənən əlaqəsi.
enum ContactChannel {
  phone('phone'),
  email('email');

  const ContactChannel(this.key);

  /// API ünvanında və cavabın sahəsində: /api/user/phone/code, `phone`.
  final String key;
}

/// Yeni nömrəyə (SMS) və ya ünvana (məktub) göndərilmiş kod. Hesab yalnız düzgün koddan sonra dəyişir.
class ContactCode extends Equatable {
  const ContactCode({required this.channel, required this.to, required this.validFor, required this.resendAfter});

  final ContactChannel channel;

  /// Kodun getdiyi yer, göstərilən formatda: +994 (50) 123-45-67 və ya ad@sirket.az
  final String to;
  final Duration validFor;

  /// Yeni kod istəməyə qalan vaxt.
  final Duration resendAfter;

  @override
  List<Object?> get props => [channel, to, validFor, resendAfter];
}
