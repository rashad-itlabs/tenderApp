import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/contact_code.dart';
import 'profile_service.dart';

class MockProfileService implements ProfileService {
  final _sent = <ContactChannel, String>{};

  @override
  Future<void> update({required String fullName, required String companyName}) =>
      Future<void>.delayed(AppConstants.mockLatency);

  @override
  Future<ContactCode> requestCode(ContactChannel channel, String to) async {
    await Future<void>.delayed(AppConstants.mockLatency);
    _sent[channel] = to;
    return ContactCode(
      channel: channel,
      to: to,
      validFor: channel == ContactChannel.email ? const Duration(minutes: 15) : AppConstants.otpLifetime,
      resendAfter: AppConstants.otpResendCooldown,
    );
  }

  /// "000000" yanlış kodu göstərir, qeydiyyatdakı kimi.
  @override
  Future<String> confirmCode(ContactChannel channel, String code) async {
    await Future<void>.delayed(AppConstants.mockLatency);
    if (code == '000000') throw const AppException(FailureCode.otpInvalid);
    return _sent.remove(channel) ?? (throw const AppException(FailureCode.otpExpired));
  }

  @override
  Future<void> sendTestEmail() => Future<void>.delayed(AppConstants.mockLatency);
}
