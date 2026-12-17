import 'package:intl/intl.dart';

import '../../../tenders/data/models/category_names.dart';
import '../../../tenders/domain/entities/tender.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/intel.dart';
import '../../domain/entities/past_tender.dart';

extension IntelPeriodApi on IntelPeriod {
  String get apiName => switch (this) {
        IntelPeriod.all => 'all',
        IntelPeriod.year => '365',
        IntelPeriod.quarter => '90',
      };
}

/// Filtrləri API parametrlərinə çevirir.
abstract final class IntelQuery {
  static final _date = DateFormat('yyyy-MM-dd', 'en_US');

  static Map<String, String> pastTenders(PastTenderFilter f, int page) => {
        'status': f.cancelled ? 'cancelled' : 'completed',
        if (f.query.isNotEmpty) 'q': f.query,
        if (f.winner.isNotEmpty) 'winner': f.winner,
        if (f.buyer.isNotEmpty) 'buyer': f.buyer,
        'winner_key': ?f.winnerKey,
        'buyer_key': ?f.buyerKey,
        'category': ?f.category?.apiName,
        'event_type': ?_type(f.type),
        if (f.minPrice case final v?) 'min_price': '$v',
        if (f.maxPrice case final v?) 'max_price': '$v',
        if (f.from case final d?) 'date_from': _date.format(d),
        if (f.to case final d?) 'date_to': _date.format(d),
        'sort': switch (f.sort) {
          PastTenderSort.newest => 'newest',
          PastTenderSort.oldest => 'oldest',
          PastTenderSort.priceDesc => 'price_desc',
          PastTenderSort.priceAsc => 'price_asc',
          PastTenderSort.savings => 'savings',
        },
        'page': '$page',
      };

  static Map<String, String> competitors(CompanyFilter<CompetitorSort> f, int page) => {
        ..._company(f, page),
        if (f.minimum > 0) 'min_wins': '${f.minimum}',
        'sort': switch (f.sort) {
          CompetitorSort.total => 'total',
          CompetitorSort.wins => 'wins',
          CompetitorSort.average => 'avg',
          CompetitorSort.recent => 'recent',
          CompetitorSort.name => 'name',
        },
      };

  static Map<String, String> buyers(CompanyFilter<BuyerSort> f, int page) => {
        ..._company(f, page),
        if (f.minimum > 0) 'min_count': '${f.minimum}',
        'sort': switch (f.sort) {
          BuyerSort.total => 'total',
          BuyerSort.count => 'count',
          BuyerSort.rate => 'rate',
          BuyerSort.recent => 'recent',
          BuyerSort.name => 'name',
        },
      };

  static Map<String, String> _company(CompanyFilter<Enum> f, int page) => {
        if (f.query.isNotEmpty) 'q': f.query,
        'period': f.period.apiName,
        'page': '$page',
      };

  /// 7 bütün açıq tender növlərini (1, 2, 7) əhatə edir.
  static String? _type(ProcurementType? type) => switch (type) {
        ProcurementType.open => '7',
        ProcurementType.quotation => '4',
        _ => null,
      };
}
