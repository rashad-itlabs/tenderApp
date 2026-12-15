import '../../../../core/models/paged_result.dart';
import '../../../../core/result/result.dart';
import '../entities/tender.dart';
import '../entities/tender_filter.dart';
import '../entities/tender_stats.dart';

abstract interface class TenderRepository {
  Future<Result<PagedResult<Tender>>> getTenders(TenderFilter filter, {int page = 1, int? pageSize});

  Future<Result<int>> countTenders(TenderFilter filter);

  Future<Result<Tender>> getTender(String id);

  Future<Result<TenderStats>> getStats();

  Future<Result<Set<String>>> getSavedIds();

  Future<Result<List<Tender>>> getSavedTenders();

  Future<Result<void>> setSaved(String id, {required bool saved});

  Future<Result<bool>> isFollowed(String id);

  Future<Result<void>> setFollowed(String id, {required bool followed});
}
