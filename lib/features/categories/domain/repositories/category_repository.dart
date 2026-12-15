import '../../../../core/result/result.dart';
import '../../../tenders/domain/entities/tender_category.dart';

abstract interface class CategoryRepository {
  /// İzlənən kateqoriyalar dəyişəndə siqnal verir (ana səhifə yenilənir).
  Stream<void> get changes;

  Future<Result<List<TenderCategory>>> getCategories();

  Future<Result<Set<CategoryCode>>> getWatched();

  Future<Result<void>> saveWatched(Set<CategoryCode> codes);
}
