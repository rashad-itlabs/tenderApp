import '../../../../core/result/result.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/account_deletion.dart';
import '../../domain/entities/contact_code.dart';
import '../../domain/repositories/profile_repository.dart';
import '../services/profile_service.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._service, this._auth);

  final ProfileService _service;
  final AuthRepository _auth;

  @override
  Future<Result<void>> update({required String fullName, required String companyName}) => guard(() async {
        await _service.update(fullName: fullName, companyName: companyName);
        await _updateUser((user) => user.copyWith(fullName: fullName, companyName: companyName));
      });

  @override
  Future<Result<ContactCode>> requestCode(ContactChannel channel, String to) => guard(() => _service.requestCode(channel, to));

  @override
  Future<Result<void>> confirmCode(ContactChannel channel, String code) => guard(() async {
        final value = await _service.confirmCode(channel, code);
        await _updateUser((user) => switch (channel) {
              ContactChannel.phone => user.copyWith(phone: value),
              ContactChannel.email => user.copyWith(email: value),
            });
      });

  @override
  Future<Result<void>> sendTestEmail() => guard(_service.sendTestEmail);

  @override
  Future<Result<bool>> canDeleteAccount() => guard(_service.canDeleteAccount);

  @override
  Future<Result<AccountDeletion>> getDeletion() => guard(_service.fetchDeletion);

  @override
  Future<Result<DeletionAnswer>> deleteAccount(String password) => guard(() => _service.deleteAccount(password));

  /// Ad, şirkət, nömrə və e-poçt bütün ekranlarda sessiyadan oxunur.
  Future<void> _updateUser(User Function(User user) change) async {
    final user = _auth.currentUser;
    if (user != null) await _auth.updateUser(change(user));
  }
}
