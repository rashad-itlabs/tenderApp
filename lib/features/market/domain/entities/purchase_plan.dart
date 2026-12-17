import 'package:equatable/equatable.dart';

import '../../../intel/domain/entities/intel.dart';
import '../../../tenders/domain/entities/tender_category.dart';

/// Planlaşdırılan satınalmanın vəziyyəti.
enum PlanState {
  planned,

  /// Bu gün və ya dünən əlavə olunub.
  added,

  /// Ayı keçib, tender isə elan olunmayıb.
  late,
  announced,

  /// Təşkilat plandan çıxarıb.
  gone,
}

/// Satınalma üsulu.
enum PlanMethod { quotation, open, openLarge, proposals, twoStage, singleSource }

enum PlanSort { month, newest, buyer }

/// Dövlət təşkilatının planındakı bir sətir. Plan vəd deyil: satınalma olmaya da bilər.
class PlanLine extends Equatable {
  const PlanLine({
    required this.id,
    required this.title,
    required this.state,
    this.month,
    this.method,
    this.category,
    this.amount,
    this.buyerName,
    this.buyerKey,
    this.buyerHasProfile = false,
    this.addedAt,
    this.tenderId,
    this.externalUrl,
    this.followed = false,
    this.canFollow = false,
  });

  final int id;
  final String title;
  final PlanState state;

  /// Planlaşdırılan ayın ilk günü; planda ay göstərilməyibsə, `null`.
  final DateTime? month;

  /// `null` — tanımadığımız üsul.
  final PlanMethod? method;
  final CategoryCode? category;

  /// Təşkilat göstərməyibsə, `null`.
  final double? amount;
  final String? buyerName;
  final String? buyerKey;

  /// Təşkilatın "Sifarişçilər"də profili var.
  final bool buyerHasProfile;
  final DateTime? addedAt;

  /// Elan olunmuş tender; bizdə yoxdursa, yerinə [externalUrl] gəlir.
  final String? tenderId;
  final String? externalUrl;
  final bool followed;
  final bool canFollow;

  @override
  List<Object?> get props => [
        id, title, state, month, method, category, amount, buyerName, buyerKey, buyerHasProfile, //
        addedAt, tenderId, externalUrl, followed, canFollow,
      ];
}

class PlanFilter extends Equatable implements IntelFilter<PlanFilter> {
  const PlanFilter({
    this.query = '',
    this.year,
    this.month,
    this.buyer = '',
    this.buyerKey,
    this.category,
    this.mine = false,
    this.openToAll = false,
    this.method,
    this.addedDays,
    this.sort = PlanSort.month,
    this.followed = false,
  });

  @override
  final String query;

  /// `null` — server özü seçir: oktyabrdan sonra növbəti il.
  final int? year;

  /// 1–12.
  final int? month;
  final String buyer;

  /// Yalnız bir təşkilatın planı; adı cavabla birlikdə gəlir ([PlanPage.buyerName]).
  final String? buyerKey;
  final CategoryCode? category;

  /// Profildə seçilmiş kateqoriyalar; [category] ilə birlikdə işləmir.
  final bool mine;

  /// İstənilən şirkətin iştirak edə bildiyi üsullar; [method] ilə birlikdə işləmir.
  final bool openToAll;
  final PlanMethod? method;

  /// Son neçə gündə əlavə olunanlar: 1 və ya 7.
  final int? addedDays;
  final PlanSort sort;

  /// Yalnız izlənənlər; server bu halda qalan şərtlərə baxmır.
  final bool followed;

  /// Filtr pəncərəsində seçilmiş şərtlərin sayı.
  int get activeCount => [
        buyer.isNotEmpty,
        category != null || mine,
        method != null || openToAll,
        addedDays != null,
        sort != PlanSort.month,
      ].where((active) => active).length;

  @override
  PlanFilter withQuery(String query) => copyWith(query: query);

  /// Boşaldıla bilən sahələr funksiya ilə verilir: `month: () => null`.
  PlanFilter copyWith({
    String? query,
    int? Function()? year,
    int? Function()? month,
    String? buyer,
    String? Function()? buyerKey,
    CategoryCode? Function()? category,
    bool? mine,
    bool? openToAll,
    PlanMethod? Function()? method,
    int? Function()? addedDays,
    PlanSort? sort,
    bool? followed,
  }) =>
      PlanFilter(
        query: query ?? this.query,
        year: year == null ? this.year : year(),
        month: month == null ? this.month : month(),
        buyer: buyer ?? this.buyer,
        buyerKey: buyerKey == null ? this.buyerKey : buyerKey(),
        category: category == null ? this.category : category(),
        mine: mine ?? this.mine,
        openToAll: openToAll ?? this.openToAll,
        method: method == null ? this.method : method(),
        addedDays: addedDays == null ? this.addedDays : addedDays(),
        sort: sort ?? this.sort,
        followed: followed ?? this.followed,
      );

  @override
  List<Object?> get props =>
      [query, year, month, buyer, buyerKey, category, mine, openToAll, method, addedDays, sort, followed];
}

/// Siyahının üstündəki rəqəm: toxunanda siyahını həmin sayda sətrə daraldır.
enum PlanTileKind { mine, openToAll, added, buyers }

class PlanTile extends Equatable {
  const PlanTile({required this.kind, required this.count, this.days, this.selected = false, this.enabled = false});

  final PlanTileKind kind;
  final int count;

  /// [PlanTileKind.added] üçün: 1 və ya 7 gün.
  final int? days;
  final bool selected;
  final bool enabled;

  @override
  List<Object?> get props => [kind, count, days, selected, enabled];
}

typedef PlanYear = ({int year, int count});

/// İlin bir ayı; [over] — ay artıq keçib.
typedef PlanMonth = ({int month, int count, bool over});

class PlanPage extends IntelPage<PlanLine> {
  const PlanPage({
    required super.items,
    required super.total,
    required super.page,
    required super.pages,
    required super.access,
    super.ready,
    required this.year,
    this.years = const [],
    this.months = const [],
    this.tiles = const [],
    this.followed = false,
    this.begun = false,
    this.hasMine = false,
    this.hasHistory = false,
    this.alerts = false,
    this.followCount = 0,
    this.buyerName,
  });

  final int year;
  final List<PlanYear> years;
  final List<PlanMonth> months;
  final List<PlanTile> tiles;

  /// İzlənən satınalmaların cavabıdır.
  final bool followed;

  /// Göstərilən dövr başlayıb: satınalmaların bir hissəsi artıq elan olunub.
  final bool begun;

  /// Profildə kateqoriya seçilib.
  final bool hasMine;

  /// "Əvvəl necə alınıb" bu hesab üçün açıqdır.
  final bool hasHistory;

  /// İzlənən satınalmanın tenderi elan olunanda mesaj göndərilir.
  final bool alerts;
  final int followCount;

  /// [PlanFilter.buyerKey]-in adı.
  final String? buyerName;

  @override
  List<Object?> get props =>
      [...super.props, year, years, months, tiles, followed, begun, hasMine, hasHistory, alerts, followCount, buyerName];
}

/// "Əvvəl necə alınıb": eyni təşkilatın əvvəlki alışları.
class PurchaseHistory extends Equatable {
  const PurchaseHistory({
    required this.paid,
    required this.same,
    required this.count,
    this.firstYear,
    this.minPrice,
    this.maxPrice,
    this.leader,
    this.buyerKey,
    this.tenderCount = 0,
    this.purchases = const [],
  });

  /// Paketsiz hesab yalnız [count] və [firstYear]-i görür.
  final bool paid;

  /// `false` — eynisi olmayıb, siyahıda yalnız oxşar alışlardır.
  final bool same;
  final int count;
  final int? firstYear;
  final double? minPrice;
  final double? maxPrice;

  /// Ən çox qazanan şirkət.
  final ({String name, int won})? leader;
  final String? buyerKey;

  /// Təşkilatın bütün tenderlərinin sayı.
  final int tenderCount;

  /// Ən yaxın 5 alış.
  final List<PastPurchase> purchases;

  @override
  List<Object?> get props =>
      [paid, same, count, firstYear, minPrice, maxPrice, leader, buyerKey, tenderCount, purchases];
}

class PastPurchase extends Equatable {
  const PastPurchase({
    required this.title,
    this.date,
    this.tenderId,
    this.externalUrl,
    this.winnerName,
    this.winnerKey,
    this.winnerHasProfile = false,
    this.price,
    this.currency = 'AZN',
    this.diffPct,
    this.fromContract = false,
  });

  final String title;
  final DateTime? date;
  final String? tenderId;
  final String? externalUrl;
  final String? winnerName;
  final String? winnerKey;
  final bool winnerHasProfile;
  final double? price;
  final String currency;

  /// Smetadan fərq, faizlə; mənfi — smetadan ucuz.
  final double? diffPct;

  /// Tenderin nəticəsi deyil, müqavilədən götürülüb.
  final bool fromContract;

  @override
  List<Object?> get props => [
        title, date, tenderId, externalUrl, winnerName, winnerKey, winnerHasProfile, //
        price, currency, diffPct, fromContract,
      ];
}
