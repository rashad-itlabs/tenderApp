import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/paged_result.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/help_request.dart';
import '../../domain/entities/tender.dart';
import '../../domain/entities/tender_filter.dart';
import '../../domain/entities/tender_stats.dart';
import '../../domain/repositories/tender_repository.dart';
import '../services/tender_service.dart';

class TenderRepositoryImpl implements TenderRepository {
  const TenderRepositoryImpl(this._service);

  final TenderService _service;

  @override
  Future<Result<PagedResult<Tender>>> getTenders(TenderFilter filter, {int page = 1, int? pageSize}) => guard(() async {
        final result = await _service.fetchTenders(filter, page: page, pageSize: pageSize ?? AppConstants.pageSize);
        return result.map((m) => m.toEntity());
      });

  @override
  Future<Result<int>> countTenders(TenderFilter filter) =>
      guard(() => _service.countTenders(filter));

  @override
  Future<Result<List<Tender>>> getRecommended({required int limit}) => guard(() async {
        // Cavabda bitmiş tenderlər də ola bilər, ona görə ehtiyatla çox istənilir.
        final models = await _service.fetchMatching(limit: limit * 3);
        final now = DateTime.now();
        return models
            .map((m) => m.toEntity())
            .where((t) => t.statusAt(now) != TenderStatus.expired)
            .take(limit)
            .toList();
      });

  @override
  Future<Result<Tender>> getTender(String id) => guard(() async => (await _service.fetchTender(id)).toEntity());

  @override
  Future<Result<ContactsAnswer>> openContacts(String id) => guard(() => _service.openContacts(id));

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
  Future<Result<void>> setReminder(String id, {required bool on}) => guard(() => _service.setReminder(id, on: on));

  @override
  Future<Result<void>> requestHelp(HelpRequest request) => guard(() => _service.requestHelp(request));
}
