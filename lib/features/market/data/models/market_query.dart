import '../../../tenders/data/models/category_names.dart';
import '../../domain/entities/contract.dart';
import '../../domain/entities/purchase_plan.dart';

/// etender-in üsul kodları.
const planMethodCodes = {
  PlanMethod.quotation: 4,
  PlanMethod.open: 7,
  PlanMethod.openLarge: 6,
  PlanMethod.proposals: 5,
  PlanMethod.twoStage: 3,
  PlanMethod.singleSource: 13,
};

const contractKindNames = {
  ContractKind.tender: 'tender',
  ContractKind.quotation: 'quotation',
  ContractKind.proposals: 'proposals',
  ContractKind.single: 'single',
  ContractKind.direct: 'direct',
  // Tanımadığımız və ya göstərilməyən üsullar bir yerdədir.
  ContractKind.other: 'rest',
};

/// Filtrləri API parametrlərinə çevirir.
abstract final class MarketQuery {
  /// Profildə seçilmiş kateqoriyalar.
  static const _mine = 'mine';

  static Map<String, String> plans(PlanFilter f, int page) => f.followed
      ? const {'followed': '1'}
      : {
          if (f.query.isNotEmpty) 'q': f.query,
          if (f.year case final v?) 'year': '$v',
          if (f.month case final v?) 'month': '$v',
          if (f.buyer.isNotEmpty) 'buyer': f.buyer,
          'buyer_key': ?f.buyerKey,
          'category': ?f.mine ? _mine : f.category?.apiName,
          'type': ?f.openToAll ? 'open' : planMethodCodes[f.method]?.toString(),
          if (f.addedDays case final v?) 'added': '$v',
          'sort': ?switch (f.sort) { PlanSort.month => null, PlanSort.newest => 'new', PlanSort.buyer => 'buyer' },
          'page': '$page',
        };

  static Map<String, String> contracts(ContractFilter f, int page) => {
        if (f.ending) 'view': 'ending',
        if (f.query.isNotEmpty) 'q': f.query,
        if (f.buyer.isNotEmpty) 'buyer': f.buyer,
        if (f.supplier.isNotEmpty) 'supplier': f.supplier,
        'buyer_key': ?f.buyerKey,
        'supplier_key': ?f.supplierKey,
        'category': ?f.mine ? _mine : f.category?.apiName,
        'kind': ?f.withoutTender ? 'without' : contractKindNames[f.kind],
        'why': ?f.reason?.name,
        if (f.minAmount case final v?) 'min_price': '$v',
        'sort': ?switch (f.sort) {
          ContractSort.standard => null,
          ContractSort.oldest => 'old',
          ContractSort.endsSoon => 'until',
          ContractSort.amountDesc => 'high',
          ContractSort.amountAsc => 'low',
        },
        'page': '$page',
      };
}
