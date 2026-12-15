import '../../../../core/storage/local_storage.dart';
import '../../domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  const OnboardingRepositoryImpl(this._storage);

  final LocalStorage _storage;

  @override
  bool get isCompleted => _storage.getBool(StorageKeys.onboardingDone) ?? false;

  @override
  Future<void> complete() => _storage.setBool(StorageKeys.onboardingDone, value: true);
}
