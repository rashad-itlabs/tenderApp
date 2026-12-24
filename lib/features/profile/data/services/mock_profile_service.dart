import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../auth/domain/entities/user.dart';
import '../../domain/entities/account_deletion.dart';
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

  @override
  Future<bool> canDeleteAccount() async => true;

  @override
  Future<AccountDeletion> fetchDeletion() async {
    await Future<void>.delayed(AppConstants.mockLatency);
    return const AccountDeletion(
      erase: [
        'Profil: ad, şirkət, e-poçt, telefon, VÖEN',
        'Saxlanmış tenderlər və axtarışlar',
        'Bildiriş qaydaları və qeydlər',
      ],
      keep: ['Ödənişlər və paketlər: adınız olmadan, yalnız hesab nömrəsi ilə (mühasibat üçün)'],
      note: 'Hesab dərhal bağlanır. Məlumatlar 30 gündən sonra silinir. '
          'Bu müddətdə şifrə ilə daxil olub «Bərpa et» basa bilərsiniz.',
    );
  }

  /// "wrong" yanlış şifrəni göstərir, istənilən digər şifrə hesabı bağlayır.
  @override
  Future<DeletionAnswer> deleteAccount(String password) async {
    await Future<void>.delayed(AppConstants.mockLatency);
    if (password == 'wrong') return const PasswordRefused('Şifrə yanlışdır.');
    return const AccountDeleted(
      AccountClosed(
        message: 'Hesabınız bağlandı. Bütün cihazlardan çıxış edildi. Məktub, SMS və bildiriş artıq getməyəcək.',
        note: 'Məlumatlarınız 30 gündən sonra silinəcək. O vaxta qədər fikrinizi dəyişsəniz, şifrə ilə daxil olun.',
      ),
    );
  }
}
