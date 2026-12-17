import 'package:equatable/equatable.dart';

import 'intel.dart';
import 'past_tender.dart';

enum CompetitorSort { total, wins, average, recent, name }

enum BuyerSort { total, count, rate, recent, name }

/// Dövlət satınalmalarında qalib gələn şirkət.
class Competitor extends Equatable {
  const Competitor({
    required this.key,
    required this.name,
    required this.wins,
    required this.total,
    required this.buyerCount,
    this.average,
    this.lastWin,
  });

  final String key;
  final String name;
  final int wins;
  final double total;
  final double? average;
  final int buyerCount;
  final DateTime? lastWin;

  @override
  List<Object?> get props => [key, name, wins, total, average, buyerCount, lastWin];
}

class CompetitorProfile extends Equatable {
  const CompetitorProfile({
    required this.access,
    required this.key,
    required this.name,
    required this.wins,
    this.aliases = const [],
    this.total = 0,
    this.average,
    this.median,
    this.minPrice,
    this.maxPrice,
    this.firstWin,
    this.lastWin,
    this.buyerCount = 0,
    this.categoryCount = 0,
    this.diffPct,
    this.diffCount = 0,
    this.buyers = const [],
    this.categories = const [],
    this.priceBuckets = const [],
    this.monthly = const [],
    this.recent = const [],
  });

  final IntelAccess access;
  final String key;
  final String name;

  /// etender-dəki başqa yazılışları.
  final List<String> aliases;

  /// Seçilmiş dövrdə; 0 olduqda qalan rəqəmlər boşdur.
  final int wins;
  final double total;
  final double? average;
  final double? median;
  final double? minPrice;
  final double? maxPrice;
  final DateTime? firstWin;
  final DateTime? lastWin;
  final int buyerCount;
  final int categoryCount;

  /// Smetadan orta fərq, faizlə; mənfi — smetadan ucuz.
  final double? diffPct;

  /// Fərqin neçə tender üzrə hesablandığı.
  final int diffCount;
  final List<IntelShare> buyers;
  final List<IntelShare> categories;
  final List<IntelShare> priceBuckets;
  final List<TimePoint> monthly;
  final List<PastTender> recent;

  @override
  List<Object?> get props => [
        access, key, name, aliases, wins, total, average, median, minPrice, maxPrice, firstWin, lastWin, //
        buyerCount, categoryCount, diffPct, diffCount, buyers, categories, priceBuckets, monthly, recent,
      ];
}

/// Tender elan edən təşkilat.
class Buyer extends Equatable {
  const Buyer({
    required this.key,
    required this.name,
    required this.completed,
    required this.cancelled,
    required this.total,
    required this.supplierCount,
    this.voens = const [],
    this.rate,
    this.lastResult,
  });

  final String key;
  final String name;

  /// Eyni adla bir neçə təşkilat ola bilər.
  final List<String> voens;
  final int completed;
  final int cancelled;

  /// Tamamlanma faizi: tamamlanan / (tamamlanan + ləğv edilən).
  final double? rate;
  final double total;
  final int supplierCount;
  final DateTime? lastResult;

  @override
  List<Object?> get props => [key, name, voens, completed, cancelled, rate, total, supplierCount, lastResult];
}

/// Təşkilatın hazırda təklif qəbul edən tenderi.
class OpenTender extends Equatable {
  const OpenTender({required this.id, required this.title, this.deadline, this.budget});

  final String id;
  final String title;
  final DateTime? deadline;
  final double? budget;

  @override
  List<Object?> get props => [id, title, deadline, budget];
}

class BuyerProfile extends Equatable {
  const BuyerProfile({
    required this.access,
    required this.key,
    required this.name,
    this.voens = const [],
    this.aliases = const [],
    this.openCount = 0,
    this.openTenders = const [],
    this.completed = 0,
    this.cancelled = 0,
    this.rate,
    this.total = 0,
    this.average,
    this.diffPct,
    this.diffCount = 0,
    this.supplierCount = 0,
    this.topShare,
    this.lastResult,
    this.suppliers = const [],
    this.categories = const [],
    this.cancelReasons = const [],
    this.monthly = const [],
    this.recent = const [],
  });

  final IntelAccess access;
  final String key;
  final String name;
  final List<String> voens;
  final List<String> aliases;

  /// Açıq tenderlərin sayı; siyahının özü ([openTenders]) yalnız paketlə gəlir.
  final int openCount;
  final List<OpenTender> openTenders;
  final int completed;
  final int cancelled;
  final double? rate;
  final double total;
  final double? average;

  /// Smetadan orta fərq, faizlə; mənfi — smetadan ucuz.
  final double? diffPct;
  final int diffCount;
  final int supplierCount;

  /// Ən böyük təchizatçının məbləğdəki payı, faizlə.
  final double? topShare;
  final DateTime? lastResult;
  final List<IntelShare> suppliers;
  final List<IntelShare> categories;
  final List<IntelShare> cancelReasons;
  final List<TimePoint> monthly;
  final List<PastTender> recent;

  bool get hasResults => completed + cancelled > 0;

  @override
  List<Object?> get props => [
        access, key, name, voens, aliases, openCount, openTenders, completed, cancelled, rate, total, average, //
        diffPct, diffCount, supplierCount, topShare, lastResult, suppliers, categories, cancelReasons, monthly, recent,
      ];
}

/// İstifadəçinin izlədiyi şirkətlər: yeni qələbələri e-poçtla gəlir.
class CompanyFollows extends Equatable {
  const CompanyFollows({required this.names, this.limit});

  /// Şirkətin açarı → adı.
  final Map<String, String> names;

  /// Paketin icazə verdiyi say; `null` — limitsiz, 0 — paket lazımdır.
  final int? limit;

  @override
  List<Object?> get props => [names, limit];
}
