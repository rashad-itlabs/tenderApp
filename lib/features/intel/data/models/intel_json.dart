import '../../../../core/utils/json_x.dart';
import '../../../../core/utils/server_time.dart';
import '../../../tenders/data/models/category_names.dart';
import '../../../tenders/data/models/tender_query.dart';
import '../../../tenders/domain/entities/tender.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/intel.dart';
import '../../domain/entities/market_analytics.dart';
import '../../domain/entities/past_tender.dart';

/// "Kəşfiyyat" cavablarını oxuyur.
///
/// Server smetadan fərqi iki cür verir: keçmiş tenderlərdə və analitikada mənfi rəqəm,
/// şirkət profillərində isə müsbət rəqəm "smetadan ucuz" deməkdir. Tətbiqdə hər yerdə
/// mənfi rəqəm "ucuz"dur (`diffPct`).
abstract final class IntelJson {
  static IntelPage<PastTender> pastTenders(Json json) {
    final stats = json.object('stats') ?? const {};
    return _page(
      json,
      _pastTender,
      total: json.integer('total_items'),
      pages: json.integer('total_pages'),
      totals: IntelTotals(
        amount: stats.number('total') ?? 0,
        average: stats.number('average') ?? 0,
        saved: stats.number('saved') ?? 0,
        diffPct: stats.number('avg_diff'),
      ),
    );
  }

  static IntelPage<Competitor> competitors(Json json) => _page(
        json,
        (row) => Competitor(
          key: row.text('key') ?? '',
          name: row.text('name') ?? '',
          wins: row.integer('wins') ?? 0,
          total: row.number('total') ?? 0,
          average: row.number('avg'),
          buyerCount: row.integer('buyers') ?? 0,
          lastWin: ServerTime.baku(row['last']),
        ),
      );

  static IntelPage<Buyer> buyers(Json json) => _page(
        json,
        (row) => Buyer(
          key: row.text('key') ?? '',
          name: row.text('name') ?? '',
          voens: _texts(row['voens']),
          completed: row.integer('completed') ?? 0,
          cancelled: row.integer('cancelled') ?? 0,
          rate: row.number('rate'),
          total: row.number('total') ?? 0,
          supplierCount: row.integer('suppliers') ?? 0,
          lastResult: ServerTime.baku(row['last']),
        ),
      );

  static CompetitorProfile competitorProfile(Json json) {
    final p = json.object('profile') ?? const {};
    return CompetitorProfile(
      access: _access(json),
      key: p.text('key') ?? '',
      name: p.text('name') ?? '',
      aliases: _texts(p['aliases']),
      wins: p.integer('wins') ?? 0,
      total: p.number('total') ?? 0,
      average: p.number('avg'),
      median: p.number('median'),
      minPrice: p.number('min'),
      maxPrice: p.number('max'),
      firstWin: ServerTime.baku(p['first']),
      lastWin: ServerTime.baku(p['last']),
      buyerCount: p.integer('buyer_count') ?? 0,
      categoryCount: p.integer('category_count') ?? 0,
      diffPct: _diff(p.number('savings')),
      diffCount: p.integer('savings_n') ?? 0,
      buyers: _shares(p, 'top_buyers'),
      categories: _shares(p, 'categories'),
      priceBuckets: _shares(p, 'price_buckets'),
      monthly: _monthly(p),
      recent: p.objects('recent').map(_recent).toList(growable: false),
    );
  }

  static BuyerProfile buyerProfile(Json json) {
    final p = json.object('profile') ?? const {};
    return BuyerProfile(
      access: _access(json),
      key: p.text('key') ?? '',
      name: p.text('name') ?? '',
      // `voen` yalnız ada tək bir VÖEN uyğun gələndə doludur.
      voens: switch (p.text('voen')) { final voen? => [voen], null => _texts(p['voens']) },
      aliases: _texts(p['aliases']),
      openCount: p.integer('open_count') ?? 0,
      openTenders: [
        for (final row in p.objects('open_tenders'))
          OpenTender(
            id: row.text('event_id') ?? '',
            title: row.text('event_name') ?? '',
            deadline: ServerTime.baku(row['end_date']),
            budget: _positive(row.number('budget')),
          ),
      ],
      completed: p.integer('completed') ?? 0,
      cancelled: p.integer('cancelled') ?? 0,
      rate: p.number('rate'),
      total: p.number('total') ?? 0,
      average: p.number('avg'),
      diffPct: _diff(p.number('savings')),
      diffCount: p.integer('savings_n') ?? 0,
      supplierCount: p.integer('supplier_count') ?? 0,
      topShare: p.number('top_share'),
      lastResult: ServerTime.baku(p['last']),
      suppliers: _shares(p, 'suppliers'),
      categories: _shares(p, 'categories'),
      cancelReasons: _shares(p, 'reasons'),
      monthly: _monthly(p),
      recent: p.objects('recent').map(_recent).toList(growable: false),
    );
  }

  static MarketAnalytics analytics(Json json) {
    final kpi = json.object('kpi') ?? const {};
    final timeline = json.object('timeline') ?? const {};
    return MarketAnalytics(
      access: _access(json),
      count: kpi.integer('count') ?? 0,
      total: kpi.number('total') ?? 0,
      average: kpi.number('average') ?? 0,
      buyerCount: kpi.integer('buyers') ?? 0,
      winnerCount: kpi.integer('winners') ?? 0,
      diffPct: kpi.number('savings_pct'),
      saved: kpi.number('saved') ?? 0,
      diffCount: kpi.integer('n_est') ?? 0,
      cancelled: kpi.integer('cancelled') ?? 0,
      cancelShare: kpi.number('cancel_share'),
      grain: TimeGrain.values.asNameMap()[timeline.text('grain')] ?? TimeGrain.month,
      timeline: [
        for (final bar in timeline.objects('bars'))
          if (DateTime.tryParse(bar.text('start') ?? '') case final start?)
            TimePoint(
              start: start,
              count: bar.integer('count') ?? 0,
              amount: bar.number('total') ?? 0,
              partial: bar.flag('partial'),
            ),
      ],
      season: _season(json.object('season')),
      categories: _shares(json, 'categories'),
      prices: _shares(json, 'prices'),
      unpriced: json.integer('unpriced') ?? 0,
      buyers: _shares(json, 'buyers'),
      winners: _shares(json, 'winners'),
    );
  }

  static Seasonality? _season(Json? json) {
    final years = json?['years'];
    if (json == null || years is! List || years.length != 2) return null;
    return Seasonality(
      fromYear: (years.first as num).toInt(),
      toYear: (years.last as num).toInt(),
      months: [
        for (final m in json.objects('months'))
          SeasonMonth(
            month: m.integer('month') ?? 1,
            share: m.number('share') ?? 0,
            averageCount: m.number('avg_count') ?? 0,
          ),
      ],
    );
  }

  static IntelAccess _access(Json json) =>
      IntelAccess(paid: json.flag('paid'), freeDays: json.integer('free_days') ?? 30);

  static IntelPage<T> _page<T>(Json json, T Function(Json row) item, {int? total, int? pages, IntelTotals? totals}) =>
      IntelPage(
        items: json.objects('items').map(item).toList(growable: false),
        total: total ?? json.integer('total') ?? 0,
        page: json.integer('page') ?? 1,
        pages: pages ?? json.integer('pages') ?? 1,
        access: _access(json),
        ready: json['ready'] != false,
        totals: totals,
      );

  static PastTender _pastTender(Json row) => PastTender(
        id: row.text('event_id') ?? '',
        title: row.text('event_name') ?? '',
        sourceUrl: row.text('etender_url') ?? '',
        // etender-in status kodları: 2 — tamamlanıb, 3 — ləğv edilib.
        cancelled: row.integer('event_status') == 3,
        type: TenderQuery.typeOf(row.integer('event_type')),
        category: CategoryNames.tryParse(row['category']),
        buyerName: row.text('buyer_name'),
        buyerKey: row.text('buyer_key'),
        winnerName: row.text('winner_name'),
        winnerKey: row.text('winner_key'),
        price: _positive(row.number('winner_price')),
        estimate: _positive(row.number('estimated_amount')),
        diffPct: row.number('diff_pct'),
        date: ServerTime.baku(row['date']),
        cancelReason: row.text('reason'),
      );

  /// Profildəki son nəticələr: qarşı tərəfin açarı yalnız keçidin içində gəlir.
  static PastTender _recent(Json row) => PastTender(
        id: row.text('event_id') ?? '',
        title: row.text('event_name') ?? '',
        sourceUrl: row.text('etender_url') ?? '',
        type: _typeByLabel(row.text('event_type')),
        buyerName: row.text('buyer_name'),
        buyerKey: _keyOf(row.text('buyer_url')),
        winnerName: row.text('winner_name'),
        winnerKey: _keyOf(row.text('winner_url')),
        price: _positive(row.number('price')),
        diffPct: _diff(row.number('savings')),
        date: ServerTime.baku(row['date']),
      );

  static List<IntelShare> _shares(Json json, String field) => [
        for (final row in json.objects(field))
          IntelShare(
            label: row.text('name') ?? row.text('label') ?? row.text('key') ?? '',
            key: row.text('key'),
            category: CategoryNames.tryParse(row['name'] ?? row['label']),
            count: row.integer('count') ?? row.integer('wins') ?? 0,
            amount: row.number('total') ?? 0,
            share: row.number('count_share') ?? row.number('share'),
            amountShare: row.number('amount_share'),
            diffPct: row.number('savings'),
            partners: row.integer('partners'),
          ),
      ];

  static List<TimePoint> _monthly(Json json) => [
        for (final row in json.objects('monthly'))
          if (DateTime.tryParse('${row.text('ym')}-01') case final start?)
            TimePoint(start: start, count: row.integer('count') ?? 0, amount: row.number('value') ?? 0),
      ];

  static double? _diff(double? savings) => savings == null ? null : -savings;

  static double? _positive(double? value) => value != null && value > 0 ? value : null;

  static String? _keyOf(String? url) => url == null ? null : Uri.tryParse(url)?.queryParameters['key'];

  static ProcurementType? _typeByLabel(String? label) => switch (label) {
        null => null,
        _ when label.startsWith('Açıq') => ProcurementType.open,
        _ when label.startsWith('İki') => ProcurementType.openTwoStage,
        _ when label.startsWith('Kotirovka') => ProcurementType.quotation,
        _ when label.startsWith('Təkliflər') => ProcurementType.proposals,
        _ => null,
      };

  static List<String> _texts(Object? value) =>
      value is List ? [for (final v in value) if ('$v'.trim().isNotEmpty) '$v'.trim()] : const [];
}
