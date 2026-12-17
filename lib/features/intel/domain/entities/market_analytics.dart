import 'package:equatable/equatable.dart';

import 'intel.dart';

/// Bazar analitikası: bir dövr və kateqoriya üzrə bütün göstəricilər.
class MarketAnalytics extends Equatable {
  const MarketAnalytics({
    required this.access,
    required this.count,
    required this.total,
    required this.average,
    required this.buyerCount,
    required this.winnerCount,
    required this.saved,
    required this.diffCount,
    required this.cancelled,
    required this.grain,
    this.diffPct,
    this.cancelShare,
    this.timeline = const [],
    this.season,
    this.categories = const [],
    this.prices = const [],
    this.unpriced = 0,
    this.buyers = const [],
    this.winners = const [],
  });

  final IntelAccess access;

  /// Başa çatmış tenderlər.
  final int count;
  final double total;
  final double average;
  final int buyerCount;
  final int winnerCount;

  /// Smetadan fərq, faizlə; mənfi — smetadan ucuz.
  final double? diffPct;
  final double saved;
  final int diffCount;
  final int cancelled;
  final double? cancelShare;

  final TimeGrain grain;
  final List<TimePoint> timeline;

  /// Yalnız bütün dövr üçün və ən azı iki tam il olduqda.
  final Seasonality? season;
  final List<IntelShare> categories;
  final List<IntelShare> prices;

  /// Qalib qiyməti məlum olmayan tenderlər ([prices]-ə daxil deyil).
  final int unpriced;
  final List<IntelShare> buyers;
  final List<IntelShare> winners;

  @override
  List<Object?> get props => [
        access, count, total, average, buyerCount, winnerCount, diffPct, saved, diffCount, cancelled, cancelShare, //
        grain, timeline, season, categories, prices, unpriced, buyers, winners,
      ];
}

/// Tenderlərin ilin aylarına orta bölgüsü.
class Seasonality extends Equatable {
  const Seasonality({required this.fromYear, required this.toYear, required this.months});

  final int fromYear;
  final int toYear;
  final List<SeasonMonth> months;

  @override
  List<Object?> get props => [fromYear, toYear, months];
}

class SeasonMonth extends Equatable {
  const SeasonMonth({required this.month, required this.share, required this.averageCount});

  /// 1–12
  final int month;

  /// İldəki pay, faizlə.
  final double share;
  final double averageCount;

  @override
  List<Object?> get props => [month, share, averageCount];
}
