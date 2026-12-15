import 'dart:async';

import '../../../../core/result/result.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../domain/repositories/category_repository.dart';
import '../services/category_service.dart';

class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl(this._service);

  final CategoryService _service;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<Result<List<TenderCategory>>> getCategories() =>
      guard(() async => (await _service.fetchCategories()).map((m) => m.toEntity()).toList());

  @override
  Future<Result<Set<CategoryCode>>> getWatched() =>
      guard(() async => (await _service.fetchWatched()).map(CategoryCode.fromKey).toSet());

  @override
  Future<Result<void>> saveWatched(Set<CategoryCode> codes) => guard(() async {
        // Sabit sıra: enum sırası ilə.
        final ordered = CategoryCode.values.where(codes.contains).map((e) => e.name).toList();
        await _service.saveWatched(ordered);
        _changes.add(null);
      });
}
