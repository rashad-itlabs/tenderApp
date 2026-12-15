abstract interface class ProfileService {
  /// `POST /api/user/profile`
  Future<void> update({required String fullName, required String companyName, required String phone});

  /// `POST /api/user/test-email`
  Future<void> sendTestEmail();
}
