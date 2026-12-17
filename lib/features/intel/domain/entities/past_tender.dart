import 'package:equatable/equatable.dart';

import '../../../tenders/domain/entities/tender.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import 'intel.dart';

/// Nəticəsi məlum olan dövlət satınalması.
class PastTender extends Equatable {
  const PastTender({
    required this.id,
    required this.title,
    required this.sourceUrl,
    this.cancelled = false,
    this.type,
    this.category,
    this.buyerName,
    this.buyerKey,
    this.winnerName,
    this.winnerKey,
    this.price,
    this.estimate,
    this.diffPct,
    this.date,
    this.cancelReason,
  });

  final String id;
  final String title;

  /// etender.gov.az səhifəsi.
  final String sourceUrl;
  final bool cancelled;
  final ProcurementType? type;
  final CategoryCode? category;
  final String? buyerName;
  final String? buyerKey;
  final String? winnerName;
  final String? winnerKey;

  /// Qalib qiyməti.
  final double? price;
  final double? estimate;

  /// Smetadan fərq, faizlə; mənfi — smetadan ucuz.
  final double? diffPct;

  /// Başa çatma və ya ləğv tarixi.
  final DateTime? date;
  final String? cancelReason;

  @override
  List<Object?> get props => [
        id, title, sourceUrl, cancelled, type, category, buyerName, buyerKey, winnerName, winnerKey, //
        price, estimate, diffPct, date, cancelReason,
      ];
}

enum PastTenderSort { newest, oldest, priceDesc, priceAsc, savings }

class PastTenderFilter extends Equatable implements IntelFilter<PastTenderFilter> {
  const PastTenderFilter({
    this.cancelled = false,
    this.query = '',
    this.winner = '',
    this.buyer = '',
    this.winnerKey,
    this.buyerKey,
    this.companyName,
    this.category,
    this.type,
    this.minPrice,
    this.maxPrice,
    this.from,
    this.to,
    this.sort = PastTenderSort.newest,
  });

  /// Server yalnız bu növlərin arxivini saxlayır.
  static const types = [ProcurementType.open, ProcurementType.quotation];

  final bool cancelled;
  @override
  final String query;
  final String winner;
  final String buyer;

  /// Profildən keçid: bir şirkətin və ya təşkilatın bütün nəticələri.
  final String? winnerKey;
  final String? buyerKey;

  /// [winnerKey] və ya [buyerKey]-in ekranda göstərilən adı.
  final String? companyName;
  final CategoryCode? category;
  final ProcurementType? type;
  final double? minPrice;
  final double? maxPrice;
  final DateTime? from;
  final DateTime? to;
  final PastTenderSort sort;

  /// Filtr pəncərəsində seçilmiş şərtlərin sayı.
  int get activeCount => [
        winner.isNotEmpty,
        buyer.isNotEmpty,
        category != null,
        type != null,
        minPrice != null || maxPrice != null,
        from != null || to != null,
        sort != PastTenderSort.newest,
      ].where((active) => active).length;

  bool get isEmpty => activeCount == 0 && query.isEmpty && companyName == null;

  @override
  PastTenderFilter withQuery(String query) => _with(query: query);

  /// Ləğv edilənlərin qalibi və qənaəti yoxdur.
  PastTenderFilter withCancelled({required bool cancelled}) => _with(
        cancelled: cancelled,
        winner: cancelled ? '' : winner,
        sort: cancelled && sort == PastTenderSort.savings ? PastTenderSort.newest : sort,
      );

  /// Profildən gələn şirkət şərti götürülür.
  PastTenderFilter withoutCompany() => _with(keepCompany: false);

  PastTenderFilter _with({bool? cancelled, String? query, String? winner, PastTenderSort? sort, bool keepCompany = true}) =>
      PastTenderFilter(
        cancelled: cancelled ?? this.cancelled,
        query: query ?? this.query,
        winner: winner ?? this.winner,
        buyer: buyer,
        winnerKey: keepCompany ? winnerKey : null,
        buyerKey: keepCompany ? buyerKey : null,
        companyName: keepCompany ? companyName : null,
        category: category,
        type: type,
        minPrice: minPrice,
        maxPrice: maxPrice,
        from: from,
        to: to,
        sort: sort ?? this.sort,
      );

  @override
  List<Object?> get props => [
        cancelled, query, winner, buyer, winnerKey, buyerKey, companyName, category, type, //
        minPrice, maxPrice, from, to, sort,
      ];
}
