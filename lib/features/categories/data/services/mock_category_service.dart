import '../../../../core/constants/app_constants.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../tenders/data/services/mock/tender_mock_data.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../models/category_model.dart';
import 'category_service.dart';

class MockCategoryService implements CategoryService {
  const MockCategoryService(this._storage);

  final LocalStorage _storage;

  static const _defaultWatched = ['construction', 'it'];

  @override
  Future<List<CategoryModel>> fetchCategories() async {
    await Future<void>.delayed(AppConstants.mockLatency * .6);
    final now = DateTime.now();
    final counts = <String, int>{};
    for (final t in TenderMockData.all.where((t) => t.deadline.isAfter(now))) {
      counts.update(t.category, (v) => v + 1, ifAbsent: () => 1);
    }
    return [for (final c in CategoryCode.values) CategoryModel(code: c.name, activeCount: counts[c.name] ?? 0)];
  }

  @override
  Future<List<String>> fetchWatched() async {
    await Future<void>.delayed(AppConstants.mockLatency * .4);
    return _storage.getStringList(StorageKeys.mockWatchedCategories) ?? _defaultWatched;
  }

  @override
  Future<void> saveWatched(List<String> codes) async {
    await Future<void>.delayed(AppConstants.mockLatency);
    await _storage.setStringList(StorageKeys.mockWatchedCategories, codes);
  }
}
