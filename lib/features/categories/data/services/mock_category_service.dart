import '../../../../core/constants/app_constants.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../subscription/data/services/subscription_service.dart';
import '../../../tenders/data/services/mock/tender_mock_data.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../domain/entities/watched_categories.dart';
import 'category_service.dart';

class MockCategoryService implements CategoryService {
  const MockCategoryService(this._storage, this._subscriptions);

  final LocalStorage _storage;
  final SubscriptionService _subscriptions;

  static const defaultWatched = ['construction', 'it'];

  @override
  Future<Map<CategoryCode, int>> fetchCounts() async {
    await Future<void>.delayed(AppConstants.mockLatency * .6);
    final counts = {for (final code in CategoryCode.values) code: 0};
    for (final t in TenderMockData.all) {
      counts.update(t.category, (v) => v + 1);
    }
    return counts;
  }

  @override
  Future<WatchedCategories> fetchWatched() async {
    final subscription = await _subscriptions.fetchCurrent();
    final stored = _storage.getStringList(StorageKeys.mockWatchedCategories) ?? defaultWatched;
    return WatchedCategories(
      codes: stored.map(CategoryCode.fromKey).toSet(),
      limit: subscription == null ? 3 : subscription.plan.categoryLimit,
    );
  }

  @override
  Future<void> saveWatched(List<CategoryCode> codes) async {
    await Future<void>.delayed(AppConstants.mockLatency);
    await _storage.setStringList(StorageKeys.mockWatchedCategories, codes.map((c) => c.name).toList());
  }
}
