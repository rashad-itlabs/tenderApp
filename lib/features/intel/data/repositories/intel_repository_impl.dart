import '../../../../core/result/result.dart';
import '../../../../core/storage/local_storage.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/intel.dart';
import '../../domain/entities/market_analytics.dart';
import '../../domain/entities/past_tender.dart';
import '../../domain/repositories/intel_repository.dart';
import '../services/intel_service.dart';

class IntelRepositoryImpl implements IntelRepository {
  const IntelRepositoryImpl(this._service, this._storage);

  final IntelService _service;
  final LocalStorage _storage;

  @override
  Future<Result<bool>> isAvailable() => guard(() async {
        final available = await _service.isAvailable();
        await _storage.setBool(StorageKeys.intelAvailable, value: available);
        return available;
      });

  @override
  bool get lastKnownAvailable => _storage.getBool(StorageKeys.intelAvailable) ?? false;

  @override
  Future<void> forgetAvailability() => _storage.remove(StorageKeys.intelAvailable);

  @override
  Future<Result<IntelPage<PastTender>>> getPastTenders(PastTenderFilter filter, int page) =>
      guard(() => _service.fetchPastTenders(filter, page));

  @override
  Future<Result<IntelPage<Competitor>>> getCompetitors(CompanyFilter<CompetitorSort> filter, int page) =>
      guard(() => _service.fetchCompetitors(filter, page));

  @override
  Future<Result<CompetitorProfile>> getCompetitor(CompanyQuery query) => guard(() => _service.fetchCompetitor(query));

  @override
  Future<Result<IntelPage<Buyer>>> getBuyers(CompanyFilter<BuyerSort> filter, int page) =>
      guard(() => _service.fetchBuyers(filter, page));

  @override
  Future<Result<BuyerProfile>> getBuyer(CompanyQuery query) => guard(() => _service.fetchBuyer(query));

  @override
  Future<Result<MarketAnalytics>> getAnalytics(AnalyticsQuery query) => guard(() => _service.fetchAnalytics(query));

  @override
  Future<Result<CompanyFollows>> getFollows() => guard(_service.fetchFollows);

  @override
  Future<Result<void>> setFollowed(String key, {required bool followed}) =>
      guard(() => _service.setFollowed(key, followed: followed));
}
