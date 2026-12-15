import 'dart:async';

import '../../../../core/result/result.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../domain/entities/watched_categories.dart';
import '../../domain/repositories/category_repository.dart';
import '../services/category_service.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._service);

  final CategoryService _service;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<Result<List<TenderCategory>>> getCategories() => guard(() async {
        final counts = await _service.fetchCounts();
        return [
          for (final code in CategoryCode.values) TenderCategory(code: code, tenderCount: counts[code] ?? 0),
        ];
      });

  @override
  Future<Result<WatchedCategories>> getWatched() => guard(_service.fetchWatched);

  @override
  Future<Result<void>> saveWatched(Set<CategoryCode> codes) => guard(() async {
        // Sabit sıra: enum sırası ilə.
        await _service.saveWatched(CategoryCode.values.where(codes.contains).toList());
        _changes.add(null);
      });
}
