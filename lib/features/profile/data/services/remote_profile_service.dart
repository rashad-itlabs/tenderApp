import '../../../account/data/account_api.dart';
import 'profile_service.dart';

class RemoteProfileService implements ProfileService {
  const RemoteProfileService(this._account);

  final AccountApi _account;

  @override
  Future<void> update({required String fullName, required String companyName, required String phone}) =>
      _account.updateProfile(fullName: fullName, companyName: companyName, phone: phone);

  @override
  Future<void> sendTestEmail() => _account.sendTestEmail();
}
