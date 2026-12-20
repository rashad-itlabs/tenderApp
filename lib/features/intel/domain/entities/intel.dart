import 'package:equatable/equatable.dart';

import '../../../tenders/domain/entities/tender_category.dart';

/// "Kəşfiyyat" bölməsinin dövrü. Paketsiz hesabda server dövrü özü seçir
/// (son [IntelAccess.freeDays] gün).
enum IntelPeriod { all, year, quarter }

/// Hesaba açıq olan bazar bölmələri (serverdə `features`).
class MarketSections extends Equatable {
  const MarketSections({this.intel = false, this.plans = false, this.contracts = false, this.contacts = false});

  /// Keçmiş tenderlər, rəqiblər, sifarişçilər, bazar analitikası.
  final bool intel;

  /// Satınalma planları.
  final bool plans;

  /// Müqavilələr.
  final bool contracts;

  /// Əlaqələr: satınalmaya cavabdeh şəxslər.
  final bool contacts;

  bool get any => intel || plans || contracts || contacts;

  @override
  List<Object?> get props => [intel, plans, contracts, contacts];
}

/// Hesabın arxivə çıxışı.
class IntelAccess extends Equatable {
  const IntelAccess({required this.paid, required this.freeDays});

  final bool paid;

  /// Paketsiz hesabın gördüyü günlərin sayı.
  final int freeDays;

  @override
  List<Object?> get props => [paid, freeDays];
}

/// Axtarışı olan siyahı filtri.
abstract interface class IntelFilter<F> {
  String get query;

  F withQuery(String query);
}

/// Rəqiblər və sifarişçilər siyahısının filtri.
class CompanyFilter<S extends Enum> extends Equatable implements IntelFilter<CompanyFilter<S>> {
  const CompanyFilter({required this.sort, this.query = '', this.minimum = 0, this.period = IntelPeriod.all});

  @override
  final String query;
  final S sort;

  /// Ən azı neçə qələbə (satınalma); 0 — məhdudiyyət yoxdur.
  final int minimum;
  final IntelPeriod period;

  @override
  CompanyFilter<S> withQuery(String query) => copyWith(query: query);

  CompanyFilter<S> copyWith({String? query, S? sort, int? minimum, IntelPeriod? period}) => CompanyFilter(
        query: query ?? this.query,
        sort: sort ?? this.sort,
        minimum: minimum ?? this.minimum,
        period: period ?? this.period,
      );

  @override
  List<Object?> get props => [query, sort, minimum, period];
}

/// Siyahının bir səhifəsi.
class IntelPage<T> extends Equatable {
  const IntelPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pages,
    required this.access,
    this.ready = true,
    this.totals,
  });

  final List<T> items;
  final int total;
  final int page;
  final int pages;
  final IntelAccess access;

  /// `false` — serverdə nəticələr arxivi hələ doldurulur.
  final bool ready;

  /// Bütün filtrlənmiş nəticələrin yekunu (yalnız keçmiş tenderlərdə).
  final IntelTotals? totals;

  bool get hasMore => page < pages;

  @override
  List<Object?> get props => [items, total, page, pages, access, ready, totals];
}

class IntelTotals extends Equatable {
  const IntelTotals({required this.amount, required this.average, required this.saved, this.diffPct});

  final double amount;
  final double average;
  final double saved;

  /// Smetadan fərq, faizlə; mənfi — smetadan ucuz.
  final double? diffPct;

  @override
  List<Object?> get props => [amount, average, saved, diffPct];
}

/// Bölgünün bir sətri: kateqoriya, qiymət aralığı, sifarişçi, təchizatçı və s.
class IntelShare extends Equatable {
  const IntelShare({
    required this.label,
    required this.count,
    this.amount = 0,
    this.key,
    this.category,
    this.share,
    this.amountShare,
    this.diffPct,
    this.partners,
  });

  final String label;
  final int count;
  final double amount;

  /// Şirkət və ya təşkilatın açarı: profilini açmaq üçün.
  final String? key;

  /// Sətir tanınan kateqoriyadırsa.
  final CategoryCode? category;

  /// Ümumi saydakı (təchizatçıda — məbləğdəki) pay, faizlə.
  final double? share;
  final double? amountShare;

  /// Smetadan fərq, faizlə; mənfi — smetadan ucuz.
  final double? diffPct;

  /// Neçə fərqli qalib və ya sifarişçi ilə işləyib.
  final int? partners;

  @override
  List<Object?> get props => [label, count, amount, key, category, share, amountShare, diffPct, partners];
}

enum TimeGrain { day, week, month }

/// Qrafikin bir sütunu.
class TimePoint extends Equatable {
  const TimePoint({required this.start, required this.count, required this.amount, this.partial = false});

  final DateTime start;
  final int count;
  final double amount;

  /// Dövr hələ bitməyib və ya yalnız bir hissəsi daxildir.
  final bool partial;

  @override
  List<Object?> get props => [start, count, amount, partial];
}
