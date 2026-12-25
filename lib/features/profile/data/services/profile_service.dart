import '../../domain/entities/account_deletion.dart';
import '../../domain/entities/contact_code.dart';

abstract interface class ProfileService {
  /// `POST /api/user/profile`
  Future<void> update({required String fullName, required String companyName});

  /// `POST /api/user/phone/code`, `POST /api/user/email/code`: kod yeni nömrəyə və ya ünvana gedir.
  Future<ContactCode> requestCode(ContactChannel channel, String to);

  /// `POST /api/user/phone`, `POST /api/user/email`: düzgün kod dəyişir. Nəticə — hesabın yeni nömrəsi və ya ünvanı.
  Future<String> confirmCode(ContactChannel channel, String code);

  /// `POST /api/user/test-email`
  Future<void> sendTestEmail();

  /// `GET /api/mobile/account`, `features.account_delete`
  Future<bool> canDeleteAccount();

  /// `GET /api/account/delete`
  Future<AccountDeletion> fetchDeletion();

  /// `POST /api/account/delete`
  Future<DeletionAnswer> deleteAccount(String password);
}
