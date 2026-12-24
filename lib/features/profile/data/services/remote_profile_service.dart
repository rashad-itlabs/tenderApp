import '../../../../core/errors/failure.dart';
import '../../../account/data/account_api.dart';
import '../../domain/entities/account_deletion.dart';
import '../../domain/entities/contact_code.dart';
import '../models/account_deletion_json.dart';
import '../models/contact_code_json.dart';
import 'profile_service.dart';

class RemoteProfileService implements ProfileService {
  const RemoteProfileService(this._account);

  final AccountApi _account;

  @override
  Future<void> update({required String fullName, required String companyName}) =>
      _account.updateProfile(fullName: fullName, companyName: companyName);

  @override
  Future<ContactCode> requestCode(ContactChannel channel, String to) async =>
      ContactCodeJson.sent(await _account.requestCode(channel.key, to), channel, to: to);

  @override
  Future<String> confirmCode(ContactChannel channel, String code) async {
    try {
      return await _account.confirmCode(channel.key, code);
    } on AppException catch (e) {
      throw ContactCodeJson.refusal(e);
    }
  }

  @override
  Future<void> sendTestEmail() => _account.sendTestEmail();

  @override
  Future<bool> canDeleteAccount() async => (await _account.fetch()).canDelete;

  @override
  Future<AccountDeletion> fetchDeletion() async => AccountDeletionJson.info(await _account.fetchDeletion());

  @override
  Future<DeletionAnswer> deleteAccount(String password) async {
    try {
      return AccountDeletionJson.deleted(await _account.deleteAccount(password));
    } on AppException catch (e) {
      return AccountDeletionJson.refused(e);
    }
  }
}
