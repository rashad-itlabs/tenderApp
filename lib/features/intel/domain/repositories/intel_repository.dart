import '../../../../core/result/result.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../entities/company.dart';
import '../entities/intel.dart';
import '../entities/market_analytics.dart';
import '../entities/past_tender.dart';

/// Şirkət profilinin sorğusu.
typedef CompanyQuery = ({String key, IntelPeriod period});

/// Bazar analitikasının sorğusu; kateqoriya `null` — bütün sahələr.
typedef AnalyticsQuery = ({IntelPeriod period, CategoryCode? category});

abstract interface class IntelRepository {
  /// Bölmə bu hesab üçün açıqdırmı.
  Future<Result<bool>> isAvailable();

  /// [isAvailable]-in bu cihazda saxlanmış son cavabı.
  bool get lastKnownAvailable;

  Future<void> forgetAvailability();

  Future<Result<IntelPage<PastTender>>> getPastTenders(PastTenderFilter filter, int page);

  Future<Result<IntelPage<Competitor>>> getCompetitors(CompanyFilter<CompetitorSort> filter, int page);

  Future<Result<CompetitorProfile>> getCompetitor(CompanyQuery query);

  Future<Result<IntelPage<Buyer>>> getBuyers(CompanyFilter<BuyerSort> filter, int page);

  Future<Result<BuyerProfile>> getBuyer(CompanyQuery query);

  Future<Result<MarketAnalytics>> getAnalytics(AnalyticsQuery query);

  Future<Result<CompanyFollows>> getFollows();

  Future<Result<void>> setFollowed(String key, {required bool followed});
}
