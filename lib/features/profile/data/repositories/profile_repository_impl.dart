import '../../../../core/result/result.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/repositories/profile_repository.dart';
import '../services/profile_service.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._service, this._auth);

  final ProfileService _service;
  final AuthRepository _auth;

  @override
  Future<Result<void>> update({required String fullName, required String companyName, required String phone}) =>
      guard(() async {
        await _service.update(fullName: fullName, companyName: companyName, phone: phone);
        // Ad və şirkət bütün ekranlarda sessiyadan oxunur.
        final user = _auth.currentUser;
        if (user != null) {
          await _auth.updateUser(user.copyWith(fullName: fullName, companyName: companyName, phone: phone));
        }
      });

  @override
  Future<Result<void>> sendTestEmail() => guard(_service.sendTestEmail);
}
