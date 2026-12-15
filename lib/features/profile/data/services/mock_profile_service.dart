import '../../../../core/constants/app_constants.dart';
import 'profile_service.dart';

class MockProfileService implements ProfileService {
  const MockProfileService();

  @override
  Future<void> update({required String fullName, required String companyName, required String phone}) =>
      Future<void>.delayed(AppConstants.mockLatency);

  @override
  Future<void> sendTestEmail() => Future<void>.delayed(AppConstants.mockLatency);
}
