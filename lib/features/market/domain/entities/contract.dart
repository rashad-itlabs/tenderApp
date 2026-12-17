import 'package:equatable/equatable.dart';

import '../../../intel/domain/entities/intel.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import 'purchase_plan.dart';

/// Müqavilənin hansı üsulla bağlandığı.
enum ContractKind { tender, quotation, proposals, single, direct, other }

/// Müqavilə bitəndən sonra eyni şeyin yenə alınacağını göstərən əlamət.
enum RenewalReason {
  /// Yeni tender artıq elan olunub.
  announced,

  /// Təşkilatın satınalma planında var.
  planned,

  /// Əvvəlki illərdə də alınıb.
  repeats,

  /// Fasiləsiz xidmət.
  continuous,

  /// Təkrar alınacağına dair əlamət yoxdur.
  once,
}

enum ContractSort {
  /// "Bütün müqavilələr"də ən yenilər, "Tezliklə bitənlər"də ən tez gözlənilənlər.
  standard,
  oldest,
  endsSoon,
  amountDesc,
  amountAsc;

  static List<ContractSort> valuesFor({required bool ending}) =>
      [standard, if (ending) endsSoon else oldest, amountDesc, amountAsc];
}

/// Tezliklə bitən müqavilənin davamı haqqında.
class Renewal extends Equatable {
  const Renewal({
    required this.reason,
    this.expected,
    this.tenderId,
    this.deadline,
    this.plan,
    this.years = const [],
    this.everyMonths,
  });

  final RenewalReason reason;

  /// Yeni tenderin gözlənildiyi ay.
  final DateTime? expected;

  /// [RenewalReason.announced]: yeni tender və təkliflərin son tarixi.
  final String? tenderId;
  final DateTime? deadline;

  /// [RenewalReason.planned]: planın həmin ayı; planlar bağlıdırsa, `null`.
  final PlanFilter? plan;

  /// [RenewalReason.repeats]: alındığı illər və təxmini fasiləsi.
  final List<int> years;
  final int? everyMonths;

  @override
  List<Object?> get props => [reason, expected, tenderId, deadline, plan, years, everyMonths];
}

/// Dövlət təşkilatının bağladığı müqavilə.
class Contract extends Equatable {
  const Contract({
    required this.id,
    required this.kind,
    this.title,
    this.withoutTender = false,
    this.amount,
    this.currency = 'AZN',
    this.signedOn,
    this.endsOn,
    this.daysLeft,
    this.category,
    this.buyerName,
    this.buyerKey,
    this.buyerHasProfile = false,
    this.supplierName,
    this.supplierKey,
    this.supplierHasProfile = false,
    this.tenderId,
    this.externalUrl,
    this.renewal,
  });

  final int id;
  final ContractKind kind;
  final String? title;
  final bool withoutTender;
  final double? amount;

  /// Boş ola bilər: təşkilat valyutanı göstərməyib.
  final String currency;
  final DateTime? signedOn;
  final DateTime? endsOn;

  /// Mənfi — artıq bitib.
  final int? daysLeft;
  final CategoryCode? category;
  final String? buyerName;
  final String? buyerKey;
  final bool buyerHasProfile;
  final String? supplierName;
  final String? supplierKey;
  final bool supplierHasProfile;

  /// Müqavilənin tenderi; bizdə yoxdursa, yerinə [externalUrl] gəlir.
  final String? tenderId;
  final String? externalUrl;

  /// Yalnız "Tezliklə bitənlər"də.
  final Renewal? renewal;

  @override
  List<Object?> get props => [
        id, kind, title, withoutTender, amount, currency, signedOn, endsOn, daysLeft, category, //
        buyerName, buyerKey, buyerHasProfile, supplierName, supplierKey, supplierHasProfile, //
        tenderId, externalUrl, renewal,
      ];
}

class ContractFilter extends Equatable implements IntelFilter<ContractFilter> {
  const ContractFilter({
    this.ending = false,
    this.query = '',
    this.buyer = '',
    this.supplier = '',
    this.buyerKey,
    this.supplierKey,
    this.companyName,
    this.category,
    this.mine = false,
    this.kind,
    this.withoutTender = false,
    this.reason,
    this.minAmount,
    this.sort = ContractSort.standard,
  });

  /// "Tezliklə bitənlər" bölməsi.
  final bool ending;
  @override
  final String query;
  final String buyer;
  final String supplier;

  /// Yalnız bir təşkilatın və ya şirkətin müqavilələri.
  final String? buyerKey;
  final String? supplierKey;

  /// [buyerKey] və ya [supplierKey]-in ekranda göstərilən adı.
  final String? companyName;
  final CategoryCode? category;

  /// Profildə seçilmiş kateqoriyalar; [category] ilə birlikdə işləmir.
  final bool mine;

  /// Yalnız "Bütün müqavilələr"də.
  final ContractKind? kind;
  final bool withoutTender;

  /// Yalnız "Tezliklə bitənlər"də.
  final RenewalReason? reason;

  /// "Tezliklə bitənlər"də `null` — hesabda saxlanmış məbləğ ([ContractPage.minAmount]).
  final int? minAmount;
  final ContractSort sort;

  /// Filtr pəncərəsində seçilmiş şərtlərin sayı.
  int get activeCount => [
        buyer.isNotEmpty,
        supplier.isNotEmpty,
        category != null || mine,
        minAmount != null,
        sort != ContractSort.standard,
      ].where((active) => active).length;

  @override
  ContractFilter withQuery(String query) => copyWith(query: query);

  /// Bölmə dəyişəndə axtarış, tərəflər və kateqoriya qalır, o biri bölmədə olmayan şərtlər götürülür.
  ContractFilter withEnding({required bool ending}) => ContractFilter(
        ending: ending,
        query: query,
        buyer: buyer,
        supplier: supplier,
        buyerKey: buyerKey,
        supplierKey: supplierKey,
        companyName: companyName,
        category: category,
        mine: mine,
      );

  ContractFilter withoutCompany() =>
      copyWith(buyerKey: () => null, supplierKey: () => null, companyName: () => null);

  /// Boşaldıla bilən sahələr funksiya ilə verilir: `kind: () => null`.
  ContractFilter copyWith({
    String? query,
    String? buyer,
    String? supplier,
    String? Function()? buyerKey,
    String? Function()? supplierKey,
    String? Function()? companyName,
    CategoryCode? Function()? category,
    bool? mine,
    ContractKind? Function()? kind,
    bool? withoutTender,
    RenewalReason? Function()? reason,
    int? Function()? minAmount,
    ContractSort? sort,
  }) =>
      ContractFilter(
        ending: ending,
        query: query ?? this.query,
        buyer: buyer ?? this.buyer,
        supplier: supplier ?? this.supplier,
        buyerKey: buyerKey == null ? this.buyerKey : buyerKey(),
        supplierKey: supplierKey == null ? this.supplierKey : supplierKey(),
        companyName: companyName == null ? this.companyName : companyName(),
        category: category == null ? this.category : category(),
        mine: mine ?? this.mine,
        kind: kind == null ? this.kind : kind(),
        withoutTender: withoutTender ?? this.withoutTender,
        reason: reason == null ? this.reason : reason(),
        minAmount: minAmount == null ? this.minAmount : minAmount(),
        sort: sort ?? this.sort,
      );

  @override
  List<Object?> get props => [
        ending, query, buyer, supplier, buyerKey, supplierKey, companyName, category, mine, kind, //
        withoutTender, reason, minAmount, sort,
      ];
}

class ContractPage extends IntelPage<Contract> {
  const ContractPage({
    required super.items,
    required super.total,
    required super.page,
    required super.pages,
    required super.access,
    super.ready,
    this.ending = false,
    this.full = true,
    this.judged = true,
    this.sum,
    this.withoutTender = 0,
    this.kinds = const {},
    this.reasons = const {},
    this.endingDays = 60,
    this.minAmount = 0,
    this.letter,
    this.hasMine = false,
    this.corrected,
  });

  /// "Tezliklə bitənlər"in cavabıdır.
  final bool ending;

  /// `false` — paketsiz hesab: yalnız say və ilk müqavilələr, filtrlər işləmir.
  final bool full;

  /// `false` — "Tezliklə bitənlər" serverdə hələ hazırlanır.
  final bool judged;

  /// Manatla olan müqavilələrin cəmi; "Tezliklə bitənlər"də yoxdur.
  final double? sum;

  /// Tendersiz bağlanmış müqavilələrin sayı.
  final int withoutTender;

  /// Üsullar və əlamətlər üzrə saylar; seçilmiş üsuldan asılı deyil.
  final Map<ContractKind, int> kinds;
  final Map<RenewalReason, int> reasons;
  final int endingDays;

  /// Hesabın "Tezliklə bitənlər"i hansı məbləğdən gördüyü.
  final int minAmount;

  /// Həftəlik məktub; `null` — hələ göndərilmir.
  final bool? letter;

  /// Profildə kateqoriya seçilib.
  final bool hasMine;

  /// Səhv yazılmış mətnin yerinə axtarılan.
  final String? corrected;

  @override
  List<Object?> get props => [
        ...super.props, ending, full, judged, sum, withoutTender, kinds, reasons, endingDays, minAmount, letter, hasMine, corrected, //
      ];
}
