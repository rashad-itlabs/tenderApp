import 'dart:math';

import '../../../../core/constants/app_constants.dart';
import '../../../intel/domain/entities/intel.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../domain/entities/contract.dart';
import '../../domain/entities/purchase_plan.dart';
import 'market_service.dart';

/// Uydurma planlar və müqavilələr (USE_MOCKS və testlər).
class MockMarketService implements MarketService {
  static const _access = IntelAccess(paid: true, freeDays: 30);
  static const _pageSize = 25;
  static const _endingDays = 60;
  static const _mine = {CategoryCode.construction, CategoryCode.it};

  static const _organisations = [
    'Nümunə Şəhər İdarəsi', 'Sınaq Təhsil Mərkəzi', 'Örnək Klinika PHŞ', 'Misal Nəqliyyat İdarəsi', 'Nümunə Su İdarəsi', //
  ];
  static const _companies = [
    '“Nümunə Tikinti” MMC', '“Sınaq Texnologiya” MMC', '“Örnək Tibb” MMC', '“Misal Logistika” MMC', '“Nümunə Enerji” ASC', //
  ];
  static const _subjects = [
    ('İnzibati binanın cari təmiri', CategoryCode.construction), //
    ('Server avadanlığının və lisenziyaların alınması', CategoryCode.it),
    ('Tibbi ləvazimatların alınması', CategoryCode.medical),
    ('Xidməti avtomobillərə texniki qulluq', CategoryCode.transport),
    ('Dəftərxana ləvazimatlarının alınması', CategoryCode.furniture),
    ('Binanın mühafizəsi xidməti', CategoryCode.security),
  ];

  /// Plan oktyabrdan sonra növbəti ildən açılır.
  static final _now = DateTime.now();
  static final _planYear = _now.month >= 10 ? _now.year + 1 : _now.year;

  final List<PlanLine> _plans = _generatePlans();
  final List<Contract> _contracts = _generateContracts();
  final Set<int> _followed = {3};
  int _minAmount = 5000;
  bool _letter = false;

  static List<PlanLine> _generatePlans() {
    final r = Random(11);
    final today = DateTime(_now.year, _now.month, _now.day);
    final lines = List.generate(140, (i) {
      final (title, category) = _subjects[r.nextInt(_subjects.length)];
      final buyer = _organisations[r.nextInt(_organisations.length)];
      final month = DateTime(_planYear, 1 + min(r.nextInt(12), r.nextInt(12)));
      final added = today.subtract(Duration(days: 1 + r.nextInt(40)));
      final announced = i % 9 == 4;
      final late = month.isBefore(DateTime(_now.year, _now.month));
      return PlanLine(
        id: i + 1,
        title: title,
        state: announced
            ? PlanState.announced
            : late
                ? PlanState.late
                : today.difference(added).inDays <= 1
                    ? PlanState.added
                    : PlanState.planned,
        month: month,
        method: PlanMethod.values[r.nextInt(PlanMethod.values.length)],
        category: category,
        amount: i % 4 == 0 ? (20 + r.nextInt(900)) * 100 : null,
        buyerName: buyer,
        buyerKey: buyer,
        buyerHasProfile: true,
        addedAt: added,
        externalUrl: announced ? 'https://etender.gov.az/main/competition/detail/${410000 + i}' : null,
        canFollow: !announced,
      );
    });
    return lines..sort((a, b) => a.month!.compareTo(b.month!));
  }

  static List<Contract> _generateContracts() {
    final r = Random(5);
    final today = DateTime(_now.year, _now.month, _now.day);
    final rows = List.generate(160, (i) {
      final (title, category) = _subjects[r.nextInt(_subjects.length)];
      final buyer = _organisations[r.nextInt(_organisations.length)];
      final supplier = _companies[min(r.nextInt(_companies.length), r.nextInt(_companies.length))];
      final kind = ContractKind.values[min(r.nextInt(5), r.nextInt(5))];
      final without = kind == ContractKind.single || kind == ContractKind.direct;
      final signed = today.subtract(Duration(days: 2 + r.nextInt(360)));
      final ends = today.add(Duration(days: r.nextInt(300) - 20));
      final days = ends.difference(today).inDays;
      return Contract(
        id: i + 1,
        title: title,
        kind: kind,
        withoutTender: without,
        amount: pow(10, 3.2 + r.nextDouble() * 2.6).roundToDouble(),
        signedOn: signed,
        endsOn: ends,
        daysLeft: days,
        category: category,
        buyerName: buyer,
        buyerKey: buyer,
        buyerHasProfile: true,
        supplierName: supplier,
        supplierKey: supplier,
        supplierHasProfile: true,
        externalUrl: without ? null : 'https://etender.gov.az/main/competition/detail/${390000 + i}',
        renewal: without || days < 0 || days > _endingDays ? null : _renewal(RenewalReason.values[i % 5], ends, buyer),
      );
    });
    return rows..sort((a, b) => b.signedOn!.compareTo(a.signedOn!));
  }

  static Renewal _renewal(RenewalReason reason, DateTime ends, String buyer) => Renewal(
        reason: reason,
        expected: reason == RenewalReason.once ? null : DateTime(ends.year, ends.month),
        deadline: reason == RenewalReason.announced ? ends : null,
        plan: reason == RenewalReason.planned ? PlanFilter(year: _planYear, buyerKey: buyer) : null,
        years: reason == RenewalReason.repeats ? [for (var y = _now.year - 2; y <= _now.year; y++) y] : const [],
        everyMonths: reason == RenewalReason.repeats ? 12 : null,
      );

  Future<void> _latency() => Future<void>.delayed(AppConstants.mockLatency);

  static bool _has(String? text, String query) => (text ?? '').toLowerCase().contains(query.toLowerCase());

  static List<T> _slice<T>(List<T> rows, int page) => rows.skip((page - 1) * _pageSize).take(_pageSize).toList();

  static int _pages(List<Object> rows) => max(1, (rows.length / _pageSize).ceil());

  static bool _inCategory(CategoryCode? own, CategoryCode? wanted, {required bool mine}) =>
      mine ? _mine.contains(own) : wanted == null || own == wanted;

  static bool _openToAll(PlanLine line) => line.method != PlanMethod.singleSource;

  static bool _addedIn(PlanLine line, int days) => _now.difference(line.addedAt!).inDays < days;

  PlanLine _withFollow(PlanLine l) => PlanLine(
        id: l.id,
        title: l.title,
        state: l.state,
        month: l.month,
        method: l.method,
        category: l.category,
        amount: l.amount,
        buyerName: l.buyerName,
        buyerKey: l.buyerKey,
        buyerHasProfile: l.buyerHasProfile,
        addedAt: l.addedAt,
        tenderId: l.tenderId,
        externalUrl: l.externalUrl,
        followed: _followed.contains(l.id),
        canFollow: l.canFollow,
      );

  @override
  Future<PlanPage> fetchPlans(PlanFilter f, int page) async {
    await _latency();
    final found = f.followed
        ? _plans.where((l) => _followed.contains(l.id)).toList()
        : _plans
            .where((l) =>
                (_has(l.title, f.query) || _has(l.buyerName, f.query)) &&
                _has(l.buyerName, f.buyer) &&
                (f.buyerKey == null || l.buyerKey == f.buyerKey) &&
                _inCategory(l.category, f.category, mine: f.mine) &&
                (!f.openToAll || _openToAll(l)) &&
                (f.method == null || l.method == f.method) &&
                (f.addedDays == null || _addedIn(l, f.addedDays!)))
            .toList();
    final shown = f.month == null || f.followed ? found : found.where((l) => l.month!.month == f.month).toList();
    switch (f.sort) {
      case PlanSort.month:
        break;
      case PlanSort.newest:
        shown.sort((a, b) => b.addedAt!.compareTo(a.addedAt!));
      case PlanSort.buyer:
        shown.sort((a, b) => a.buyerName!.compareTo(b.buyerName!));
    }
    PlanTile tile(PlanTileKind kind, bool Function(PlanLine line) fits, {required bool selected, int? days}) {
      final count = shown.where(fits).length;
      return PlanTile(kind: kind, count: count, days: days, selected: selected, enabled: selected || count > 0);
    }

    return PlanPage(
      items: [for (final line in _slice(shown, page)) _withFollow(line)],
      total: shown.length,
      page: page,
      pages: f.followed ? 1 : _pages(shown),
      access: _access,
      year: _planYear,
      followed: f.followed,
      years: [(year: _planYear, count: _plans.length)],
      months: f.followed
          ? const []
          : [
              for (var m = 1; m <= 12; m++)
                (
                  month: m,
                  count: found.where((l) => l.month!.month == m).length,
                  over: DateTime(_planYear, m).isBefore(DateTime(_now.year, _now.month)),
                ),
            ],
      tiles: f.followed
          ? const []
          : [
              if (f.category == null)
                tile(PlanTileKind.mine, (l) => _mine.contains(l.category), selected: f.mine)
              else if (f.method == null)
                tile(PlanTileKind.openToAll, _openToAll, selected: f.openToAll),
              tile(PlanTileKind.added, (l) => _addedIn(l, 7), selected: f.addedDays != null, days: 7),
              PlanTile(kind: PlanTileKind.buyers, count: shown.map((l) => l.buyerKey).toSet().length),
            ],
      hasMine: true,
      hasHistory: true,
      alerts: true,
      followCount: _followed.length,
      buyerName: f.buyerKey,
    );
  }

  @override
  Future<PurchaseHistory> fetchPurchaseHistory(int planId) async {
    await _latency();
    final line = _plans.firstWhere((l) => l.id == planId);
    final base = 8000 + planId * 130.0;
    return PurchaseHistory(
      paid: true,
      same: planId.isOdd,
      count: 3,
      firstYear: _now.year - 3,
      minPrice: planId.isOdd ? base : null,
      maxPrice: planId.isOdd ? (base * 1.2).roundToDouble() : null,
      leader: planId.isOdd ? (name: _companies[0], won: 2) : null,
      buyerKey: line.buyerKey,
      tenderCount: 42,
      purchases: [
        for (var i = 0; i < 3; i++)
          PastPurchase(
            title: line.title,
            date: DateTime(_now.year - 1 - i, 3, 12 + i),
            externalUrl: i == 2 ? null : 'https://etender.gov.az/main/competition/detail/${330000 + i}',
            winnerName: _companies[i == 1 ? 1 : 0],
            winnerKey: _companies[i == 1 ? 1 : 0],
            winnerHasProfile: true,
            price: (base * (1.2 - i * .1)).roundToDouble(),
            diffPct: i == 2 ? null : -6.4 + i * 8,
            fromContract: i == 2,
          ),
      ],
    );
  }

  @override
  Future<void> setPlanFollowed(int planId, {required bool followed}) async {
    await _latency();
    followed ? _followed.add(planId) : _followed.remove(planId);
  }

  static Contract _withoutRenewal(Contract c) => Contract(
        id: c.id,
        title: c.title,
        kind: c.kind,
        withoutTender: c.withoutTender,
        amount: c.amount,
        currency: c.currency,
        signedOn: c.signedOn,
        endsOn: c.endsOn,
        daysLeft: c.daysLeft,
        category: c.category,
        buyerName: c.buyerName,
        buyerKey: c.buyerKey,
        buyerHasProfile: c.buyerHasProfile,
        supplierName: c.supplierName,
        supplierKey: c.supplierKey,
        supplierHasProfile: c.supplierHasProfile,
        tenderId: c.tenderId,
        externalUrl: c.externalUrl,
      );

  @override
  Future<ContractPage> fetchContracts(ContractFilter f, int page) async {
    await _latency();
    final least = f.minAmount ?? (f.ending ? _minAmount : 0);
    final found = _contracts
        .where((c) =>
            (!f.ending || c.renewal != null) &&
            _has(c.title, f.query) &&
            _has(c.buyerName, f.buyer) &&
            _has(c.supplierName, f.supplier) &&
            (f.buyerKey == null || c.buyerKey == f.buyerKey) &&
            (f.supplierKey == null || c.supplierKey == f.supplierKey) &&
            _inCategory(c.category, f.category, mine: f.mine) &&
            c.amount! >= least)
        .toList();
    final shown = found
        .where((c) => f.ending
            ? (f.reason == null ? c.renewal!.reason != RenewalReason.once : c.renewal!.reason == f.reason)
            : (!f.withoutTender || c.withoutTender) && (f.kind == null || c.kind == f.kind))
        .toList();
    switch (f.sort) {
      case ContractSort.standard || ContractSort.endsSoon:
        if (f.ending) shown.sort((a, b) => a.endsOn!.compareTo(b.endsOn!));
      case ContractSort.oldest:
        shown.sort((a, b) => a.signedOn!.compareTo(b.signedOn!));
      case ContractSort.amountDesc:
        shown.sort((a, b) => b.amount!.compareTo(a.amount!));
      case ContractSort.amountAsc:
        shown.sort((a, b) => a.amount!.compareTo(b.amount!));
    }
    return ContractPage(
      // Yenə alınmanın səbəbi yalnız "Tezliklə bitənlər"də gəlir.
      items: [for (final c in _slice(shown, page)) f.ending ? c : _withoutRenewal(c)],
      total: shown.length,
      page: page,
      pages: _pages(shown),
      access: _access,
      ending: f.ending,
      sum: f.ending ? null : shown.fold<double>(0, (s, c) => s + c.amount!),
      withoutTender: f.ending ? 0 : shown.where((c) => c.withoutTender).length,
      kinds: f.ending
          ? const {}
          : {
              for (final kind in ContractKind.values)
                if (found.where((c) => c.kind == kind).length case final count when count > 0) kind: count,
            },
      reasons: f.ending
          ? {for (final reason in RenewalReason.values) reason: found.where((c) => c.renewal!.reason == reason).length}
          : const {},
      endingDays: _endingDays,
      minAmount: _minAmount,
      letter: f.ending ? _letter : null,
      hasMine: true,
    );
  }

  @override
  Future<void> saveMinAmount(int amount) async {
    await _latency();
    _minAmount = amount;
  }

  @override
  Future<void> setLetter({required bool enabled}) async {
    await _latency();
    _letter = enabled;
  }
}
