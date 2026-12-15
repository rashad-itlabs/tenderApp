import '../../../account/data/account_api.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../domain/entities/watched_categories.dart';
import 'category_service.dart';

class RemoteCategoryService implements CategoryService {
  const RemoteCategoryService(this._account);

  final AccountApi _account;

  @override
  Future<Map<CategoryCode, int>> fetchCounts() async => (await _account.fetch()).categoryCounts;

  @override
  Future<WatchedCategories> fetchWatched() async {
    final account = await _account.fetch();
    return WatchedCategories(codes: account.watched, limit: account.categoryLimit);
  }

  @override
  Future<void> saveWatched(List<CategoryCode> codes) => _account.updateProfile(categories: codes);
}
