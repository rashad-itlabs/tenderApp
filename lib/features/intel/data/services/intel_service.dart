import '../../domain/entities/company.dart';
import '../../domain/entities/intel.dart';
import '../../domain/entities/market_analytics.dart';
import '../../domain/entities/past_tender.dart';
import '../../domain/repositories/intel_repository.dart';

/// "Kəşfiyyat" API-si (docs/MOBILE-API.md, §6).
abstract interface class IntelService {
  /// `GET /api/mobile/account` → `features`
  Future<MarketSections> fetchSections();

  /// `GET /api/mobile/intel/past-tenders`
  Future<IntelPage<PastTender>> fetchPastTenders(PastTenderFilter filter, int page);

  /// `GET /api/mobile/intel/competitors`
  Future<IntelPage<Competitor>> fetchCompetitors(CompanyFilter<CompetitorSort> filter, int page);

  /// `GET /api/mobile/intel/competitors/profile`
  Future<CompetitorProfile> fetchCompetitor(CompanyQuery query);

  /// `GET /api/mobile/intel/buyers`
  Future<IntelPage<Buyer>> fetchBuyers(CompanyFilter<BuyerSort> filter, int page);

  /// `GET /api/mobile/intel/buyers/profile`
  Future<BuyerProfile> fetchBuyer(CompanyQuery query);

  /// `GET /api/mobile/intel/analytics`
  Future<MarketAnalytics> fetchAnalytics(AnalyticsQuery query);

  /// `GET /api/intel/follows`
  Future<CompanyFollows> fetchFollows();

  /// `POST /api/intel/follows` və `DELETE /api/intel/follows?key=`
  Future<void> setFollowed(String key, {required bool followed});
}
