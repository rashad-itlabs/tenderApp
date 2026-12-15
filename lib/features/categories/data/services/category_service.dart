import '../../../tenders/domain/entities/tender_category.dart';
import '../../domain/entities/watched_categories.dart';

abstract interface class CategoryService {
  /// `GET /api/mobile/account` → `category_counts`
  Future<Map<CategoryCode, int>> fetchCounts();

  /// `GET /api/mobile/account` → `categories`, `plan.max_categories`
  Future<WatchedCategories> fetchWatched();

  /// `POST /api/user/profile`
  Future<void> saveWatched(List<CategoryCode> codes);
}
