import 'dart:math';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../tenders/data/models/category_names.dart';
import '../../../tenders/domain/entities/tender.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/intel.dart';
import '../../domain/entities/market_analytics.dart';
import '../../domain/entities/past_tender.dart';
import '../../domain/repositories/intel_repository.dart';
import 'intel_service.dart';

/// Uydurma arxiv üzərində serverin hesablamalarını təqlid edir (USE_MOCKS və testlər).
class MockIntelService implements IntelService {
  static const _access = IntelAccess(paid: true, freeDays: 30);
  static const _pageSize = 25;
  static const _followLimit = 10;

  static const _companies = [
    '“Nümunə Tikinti” MMC', '“Sınaq Texnologiya” MMC', '“Örnək Tibb” MMC', '“Misal Logistika” MMC', //
    '“Nümunə Enerji” ASC', '“Sınaq Təchizat” MMC', '“Örnək Servis” MMC', '“Misal Mebel” MMC',
  ];
  static const _organisations = [
    'Nümunə Şəhər İdarəsi', 'Sınaq Təhsil Mərkəzi', 'Örnək Klinika PHŞ', 'Misal Nəqliyyat İdarəsi', 'Nümunə Su İdarəsi', //
  ];
  static const _subjects = [
    'Binanın əsaslı təmiri', 'Server avadanlığının alınması', 'Tibbi ləvazimatların alınması', //
    'Nəqliyyat xidmətləri', 'Dəftərxana ləvazimatları', 'Nasos avadanlığının alınması',
  ];
  static const _categories = [
    CategoryCode.construction, CategoryCode.it, CategoryCode.medical, //
    CategoryCode.transport, CategoryCode.furniture, CategoryCode.energy,
  ];

  static final List<PastTender> _archive = _generate();

  final Map<String, String> _follows = {_companies[1]: _companies[1]};

  static List<PastTender> _generate() {
    final r = Random(7);
    final now = DateTime.now();
    final rows = List.generate(420, (i) {
      final subject = r.nextInt(_subjects.length);
      final buyer = _organisations[r.nextInt(_organisations.length)];
      final winner = _companies[min(r.nextInt(_companies.length), r.nextInt(_companies.length))];
      final cancelled = r.nextInt(9) == 0;
      final estimate = (pow(10, 3.6 + r.nextDouble() * 2.6)).roundToDouble();
      final price = (estimate * (.78 + r.nextDouble() * .26)).roundToDouble();
      return PastTender(
        id: '${340000 + i}',
        title: _subjects[subject],
        sourceUrl: 'https://www.etender.gov.az/main/competition/detail/${340000 + i}',
        cancelled: cancelled,
        type: i.isEven ? ProcurementType.open : ProcurementType.quotation,
        category: _categories[subject],
        buyerName: buyer,
        buyerKey: buyer,
        winnerName: cancelled ? null : winner,
        winnerKey: cancelled ? null : winner,
        price: cancelled ? null : price,
        estimate: estimate,
        diffPct: cancelled ? null : (price - estimate) * 100 / estimate,
        date: now.subtract(Duration(days: r.nextInt(1100), hours: 1 + r.nextInt(8))),
        cancelReason: cancelled ? 'Kifayət qədər iştirakçı olmayıb' : null,
      );
    });
    return rows..sort((a, b) => b.date!.compareTo(a.date!));
  }

  Future<void> _latency() => Future<void>.delayed(AppConstants.mockLatency);

  static Iterable<PastTender> _within(IntelPeriod period) {
    final days = switch (period) { IntelPeriod.all => 100000, IntelPeriod.year => 365, IntelPeriod.quarter => 90 };
    final since = DateTime.now().subtract(Duration(days: days));
    return _archive.where((t) => t.date!.isAfter(since));
  }

  static bool _has(String? text, String query) => (text ?? '').toLowerCase().contains(query.toLowerCase());

  static double _sum(Iterable<PastTender> rows) => rows.fold(0, (s, t) => s + (t.price ?? 0));

  static double? _diff(Iterable<PastTender> rows) {
    final estimate = rows.fold(0.0, (s, t) => s + t.estimate!);
    return estimate == 0 ? null : (_sum(rows) - estimate) * 100 / estimate;
  }

  static Map<K, List<PastTender>> _group<K>(Iterable<PastTender> rows, K Function(PastTender t) key) {
    final groups = <K, List<PastTender>>{};
    for (final t in rows) {
      (groups[key(t)] ??= []).add(t);
    }
    return groups;
  }

  static IntelPage<T> _page<T>(List<T> all, int page, {IntelTotals? totals}) => IntelPage(
        items: all.skip((page - 1) * _pageSize).take(_pageSize).toList(),
        total: all.length,
        page: page,
        pages: max(1, (all.length / _pageSize).ceil()),
        access: _access,
        totals: totals,
      );

  static List<IntelShare> _shares(Iterable<PastTender> rows, String Function(PastTender t) key, {bool byAmount = true}) {
    final total = _sum(rows);
    final shares = [
      for (final MapEntry(:key, value: group) in _group(rows, key).entries)
        IntelShare(
          label: key,
          key: key,
          category: CategoryNames.tryParse(key),
          count: group.length,
          amount: _sum(group),
          share: total == 0 ? 0 : _sum(group) * 100 / total,
          diffPct: CategoryNames.tryParse(key) == null ? null : _diff(group),
          partners: _group(group, (t) => '${t.buyerKey}${t.winnerKey}').length,
        ),
    ];
    return shares..sort((a, b) => byAmount ? b.amount.compareTo(a.amount) : b.count.compareTo(a.count));
  }

  static List<IntelShare> _priceShares(Iterable<PastTender> rows) {
    final (count, total) = (rows.length, _sum(rows));
    return [
      for (final (label, low, high) in const [
        ('10 min AZN-dək', 0.0, 1e4),
        ('10–100 min AZN', 1e4, 1e5),
        ('100 min – 1 mln AZN', 1e5, 1e6),
        ('1 mln AZN-dən çox', 1e6, double.infinity),
      ])
        if (rows.where((t) => t.price! >= low && t.price! < high).toList() case final group)
          IntelShare(
            label: label,
            count: group.length,
            amount: _sum(group),
            share: count == 0 ? 0 : group.length * 100 / count,
            amountShare: total == 0 ? 0 : _sum(group) * 100 / total,
          ),
    ];
  }

  static List<TimePoint> _monthly(Iterable<PastTender> rows, {int? last}) {
    final groups = _group(rows, (t) => DateTime(t.date!.year, t.date!.month));
    if (groups.isEmpty) return const [];
    final now = DateTime.now();
    final first = groups.keys.reduce((a, b) => a.isBefore(b) ? a : b);
    final months = [
      for (var m = first; !m.isAfter(now); m = DateTime(m.year, m.month + 1))
        TimePoint(
          start: m,
          count: groups[m]?.length ?? 0,
          amount: _sum(groups[m] ?? const []),
          partial: m.year == now.year && m.month == now.month,
        ),
    ];
    return last == null ? months : months.skip(max(0, months.length - last)).toList();
  }

  @override
  Future<MarketSections> fetchSections() async => 
      const MarketSections(intel: true, plans: true, contracts: true, contacts: true);

  @override
  Future<IntelPage<PastTender>> fetchPastTenders(PastTenderFilter f, int page) async {
    await _latency();
    double value(PastTender t) => t.price ?? t.estimate ?? 0;
    final rows = _archive
        .where((t) =>
            t.cancelled == f.cancelled &&
            _has(t.title, f.query) &&
            _has(t.winnerName, f.winner) &&
            _has(t.buyerName, f.buyer) &&
            (f.winnerKey == null || t.winnerKey == f.winnerKey) &&
            (f.buyerKey == null || t.buyerKey == f.buyerKey) &&
            (f.category == null || t.category == f.category) &&
            (f.type == null || t.type == f.type) &&
            value(t) >= (f.minPrice ?? 0) &&
            value(t) <= (f.maxPrice ?? double.infinity) &&
            (f.from == null || !t.date!.isBefore(f.from!)) &&
            (f.to == null || t.date!.isBefore(f.to!.add(const Duration(days: 1)))))
        .toList();
    switch (f.sort) {
      case PastTenderSort.newest:
        break;
      case PastTenderSort.oldest:
        rows.sort((a, b) => a.date!.compareTo(b.date!));
      case PastTenderSort.priceDesc:
        rows.sort((a, b) => value(b).compareTo(value(a)));
      case PastTenderSort.priceAsc:
        rows.sort((a, b) => value(a).compareTo(value(b)));
      case PastTenderSort.savings:
        rows.sort((a, b) => (a.diffPct ?? 0).compareTo(b.diffPct ?? 0));
    }
    final amount = rows.fold(0.0, (s, t) => s + value(t));
    final estimate = rows.fold(0.0, (s, t) => s + t.estimate!);
    return _page(
      rows,
      page,
      totals: IntelTotals(
        amount: amount,
        average: rows.isEmpty ? 0 : amount / rows.length,
        saved: max(0, estimate - amount),
        diffPct: f.cancelled ? null : _diff(rows),
      ),
    );
  }

  @override
  Future<IntelPage<Competitor>> fetchCompetitors(CompanyFilter<CompetitorSort> f, int page) async {
    await _latency();
    final companies = [
      for (final MapEntry(:key, value: wins) in _group(_within(f.period).where((t) => !t.cancelled), (t) => t.winnerKey!).entries)
        if (_has(key, f.query) && wins.length >= f.minimum)
          Competitor(
            key: key,
            name: key,
            wins: wins.length,
            total: _sum(wins),
            average: _sum(wins) / wins.length,
            buyerCount: _group(wins, (t) => t.buyerKey).length,
            lastWin: wins.first.date,
          ),
    ];
    companies.sort((a, b) => switch (f.sort) {
          CompetitorSort.total => b.total.compareTo(a.total),
          CompetitorSort.wins => b.wins.compareTo(a.wins),
          CompetitorSort.average => b.average!.compareTo(a.average!),
          CompetitorSort.recent => b.lastWin!.compareTo(a.lastWin!),
          CompetitorSort.name => a.name.compareTo(b.name),
        });
    return _page(companies, page);
  }

  @override
  Future<CompetitorProfile> fetchCompetitor(CompanyQuery query) async {
    await _latency();
    if (!_companies.contains(query.key)) throw const AppException(FailureCode.notFound);
    final wins = _within(query.period).where((t) => t.winnerKey == query.key).toList();
    if (wins.isEmpty) return CompetitorProfile(access: _access, key: query.key, name: query.key, wins: 0);
    final prices = [for (final t in wins) t.price!]..sort();
    final categories = _shares(wins, (t) => t.category!.apiName, byAmount: false);
    return CompetitorProfile(
      access: _access,
      key: query.key,
      name: query.key,
      wins: wins.length,
      total: _sum(wins),
      average: _sum(wins) / wins.length,
      median: prices[prices.length ~/ 2],
      minPrice: prices.first,
      maxPrice: prices.last,
      firstWin: wins.last.date,
      lastWin: wins.first.date,
      buyerCount: _group(wins, (t) => t.buyerKey).length,
      categoryCount: categories.length,
      diffPct: _diff(wins),
      diffCount: wins.length,
      buyers: _shares(wins, (t) => t.buyerKey!),
      categories: categories,
      priceBuckets: _priceShares(wins),
      monthly: _monthly(wins, last: 24),
      recent: wins.take(5).toList(),
    );
  }

  @override
  Future<IntelPage<Buyer>> fetchBuyers(CompanyFilter<BuyerSort> f, int page) async {
    await _latency();
    final buyers = [
      for (final MapEntry(:key, value: rows) in _group(_within(f.period), (t) => t.buyerKey!).entries)
        if (rows.where((t) => !t.cancelled).toList() case final done
            when (_has(key, f.query) || _has(_voen(key), f.query)) && rows.length >= f.minimum)
          Buyer(
            key: key,
            name: key,
            voens: [_voen(key)],
            completed: done.length,
            cancelled: rows.length - done.length,
            rate: done.length * 100 / rows.length,
            total: _sum(done),
            supplierCount: _group(done, (t) => t.winnerKey).length,
            lastResult: done.firstOrNull?.date,
          ),
    ];
    buyers.sort((a, b) => switch (f.sort) {
          BuyerSort.total => b.total.compareTo(a.total),
          BuyerSort.count => b.completed.compareTo(a.completed),
          BuyerSort.rate => b.rate!.compareTo(a.rate!),
          BuyerSort.recent => b.lastResult!.compareTo(a.lastResult!),
          BuyerSort.name => a.name.compareTo(b.name),
        });
    return _page(buyers, page);
  }

  static String _voen(String buyer) => '${1400000001 + _organisations.indexOf(buyer) * 1111}';

  @override
  Future<BuyerProfile> fetchBuyer(CompanyQuery query) async {
    await _latency();
    if (!_organisations.contains(query.key)) throw const AppException(FailureCode.notFound);
    final rows = _within(query.period).where((t) => t.buyerKey == query.key).toList();
    final done = rows.where((t) => !t.cancelled).toList();
    final suppliers = _shares(done, (t) => t.winnerKey!);
    return BuyerProfile(
      access: _access,
      key: query.key,
      name: query.key,
      voens: [_voen(query.key)],
      completed: done.length,
      cancelled: rows.length - done.length,
      rate: rows.isEmpty ? null : done.length * 100 / rows.length,
      total: _sum(done),
      average: done.isEmpty ? null : _sum(done) / done.length,
      diffPct: _diff(done),
      diffCount: done.length,
      supplierCount: suppliers.length,
      topShare: suppliers.firstOrNull?.share,
      lastResult: done.firstOrNull?.date,
      suppliers: suppliers,
      categories: _shares(done, (t) => t.category!.apiName, byAmount: false),
      cancelReasons: _shares(rows.where((t) => t.cancelled), (t) => t.cancelReason!),
      monthly: _monthly(done, last: 24),
      recent: done.take(5).toList(),
    );
  }

  @override
  Future<MarketAnalytics> fetchAnalytics(AnalyticsQuery query) async {
    await _latency();
    final rows = _within(query.period).where((t) => query.category == null || t.category == query.category).toList();
    final done = rows.where((t) => !t.cancelled).toList();
    final cancelled = rows.length - done.length;
    final total = _sum(done);
    return MarketAnalytics(
      access: _access,
      count: done.length,
      total: total,
      average: done.isEmpty ? 0 : total / done.length,
      buyerCount: _group(done, (t) => t.buyerKey).length,
      winnerCount: _group(done, (t) => t.winnerKey).length,
      diffPct: _diff(done),
      saved: max(0, done.fold(0.0, (s, t) => s + t.estimate!) - total),
      diffCount: done.length,
      cancelled: cancelled,
      cancelShare: rows.isEmpty ? null : cancelled * 100 / rows.length,
      grain: TimeGrain.month,
      timeline: _monthly(done),
      season: query.period == IntelPeriod.all ? _season(done) : null,
      categories: _shares(done, (t) => t.category!.apiName, byAmount: false),
      prices: _priceShares(done),
      buyers: _shares(done, (t) => t.buyerKey!),
      winners: _shares(done, (t) => t.winnerKey!),
    );
  }

  static Seasonality _season(List<PastTender> rows) {
    final year = DateTime.now().year;
    return Seasonality(
      fromYear: year - 2,
      toYear: year - 1,
      months: [
        for (var m = 1; m <= 12; m++)
          if (rows.where((t) => t.date!.month == m).length case final count)
            SeasonMonth(month: m, share: rows.isEmpty ? 0 : count * 100 / rows.length, averageCount: count / 3),
      ],
    );
  }

  @override
  Future<CompanyFollows> fetchFollows() async {
    await _latency();
    return CompanyFollows(names: {..._follows}, limit: _followLimit);
  }

  @override
  Future<void> setFollowed(String key, {required bool followed}) async {
    await _latency();
    if (!followed) {
      _follows.remove(key);
      return;
    }
    if (_follows.length >= _followLimit) {
      throw const AppException(FailureCode.rejected, 'Limitə çatdınız: paketiniz $_followLimit şirkət izləməyə imkan verir.');
    }
    _follows[key] = key;
  }
}
