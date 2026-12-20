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
  Future<Result<MarketSections>> getSections() => guard(() async {
        final sections = await _service.fetchSections();
        await _storage.setBool(StorageKeys.intelAvailable, value: sections.intel);
        await _storage.setBool(StorageKeys.plansAvailable, value: sections.plans);
        await _storage.setBool(StorageKeys.contractsAvailable, value: sections.contracts);
        await _storage.setBool(StorageKeys.contactsAvailable, value: sections.contacts);
        return sections;
      });

  @override
  MarketSections get lastKnownSections => MarketSections(
        intel: _storage.getBool(StorageKeys.intelAvailable) ?? false,
        plans: _storage.getBool(StorageKeys.plansAvailable) ?? false,
        contracts: _storage.getBool(StorageKeys.contractsAvailable) ?? false,
        contacts: _storage.getBool(StorageKeys.contactsAvailable) ?? false,
      );

  @override
  Future<void> forgetSections() async {
    for (final key in [
      StorageKeys.intelAvailable,
      StorageKeys.plansAvailable,
      StorageKeys.contractsAvailable,
      StorageKeys.contactsAvailable,
    ]) {
      await _storage.remove(key);
    }
  }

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
