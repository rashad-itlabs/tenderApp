import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/paged_result.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/tender.dart';
import '../../domain/entities/tender_filter.dart';
import '../../domain/entities/tender_stats.dart';
import '../../domain/repositories/tender_repository.dart';
import '../models/tender_query.dart';
import '../services/tender_service.dart';

class TenderRepositoryImpl implements TenderRepository {
  const TenderRepositoryImpl(this._service);

  final TenderService _service;

  @override
  Future<Result<PagedResult<Tender>>> getTenders(TenderFilter filter, {int page = 1, int? pageSize}) => guard(() async {
        final query = TenderQuery.fromFilter(filter, page: page, pageSize: pageSize ?? AppConstants.pageSize);
        final result = await _service.fetchTenders(query);
        return result.map((m) => m.toEntity());
      });

  @override
  Future<Result<int>> countTenders(TenderFilter filter) =>
      guard(() => _service.countTenders(TenderQuery.fromFilter(filter)));

  @override
  Future<Result<Tender>> getTender(String id) => guard(() async => (await _service.fetchTender(id)).toEntity());

  @override
  Future<Result<TenderStats>> getStats() => guard(() async => (await _service.fetchStats()).toEntity());

  @override
  Future<Result<Set<String>>> getSavedIds() => guard(() async => (await _service.fetchSavedIds()).toSet());

  @override
  Future<Result<List<Tender>>> getSavedTenders() =>
      guard(() async => (await _service.fetchSavedTenders()).map((m) => m.toEntity()).toList());

  @override
  Future<Result<void>> setSaved(String id, {required bool saved}) =>
      guard(() => _service.setSaved(id, saved: saved));

  @override
  Future<Result<bool>> isFollowed(String id) => guard(() => _service.fetchFollowed(id));

  @override
  Future<Result<void>> setFollowed(String id, {required bool followed}) =>
      guard(() => _service.setFollowed(id, followed: followed));
}
