import '../../../../core/utils/json_x.dart';
import '../../../../core/utils/server_time.dart';
import '../../../intel/domain/entities/intel.dart';
import '../../../tenders/data/models/category_names.dart';
import '../../domain/entities/contract.dart';
import '../../domain/entities/purchase_plan.dart';
import 'market_query.dart';

/// Satınalma planları və müqavilələrin cavablarını oxuyur (docs/MOBILE-API.md, §6).
abstract final class MarketJson {
  static PlanPage plans(Json json) => PlanPage(
        items: json.objects('items').map(_line).toList(growable: false),
        total: json.integer('total') ?? 0,
        page: json.integer('page') ?? 1,
        pages: json.integer('pages') ?? 1,
        // Planlarda günlük məhdudiyyət yoxdur: paketsiz hesab ilk sətirləri görür.
        access: IntelAccess(paid: json.flag('paid'), freeDays: 0),
        ready: json['ready'] != false,
        year: json.integer('year') ?? DateTime.now().year,
        years: [
          for (final row in json.objects('years'))
            if (row.integer('year') case final year?) (year: year, count: row.integer('count') ?? 0),
        ],
        months: [
          for (final row in json.objects('months'))
            if (row.integer('month') case final month?)
              (month: month, count: row.integer('count') ?? 0, over: row.flag('over')),
        ],
        tiles: json.objects('tiles').map(_tile).nonNulls.toList(growable: false),
        followed: json.flag('followed'),
        begun: json.flag('begun'),
        hasMine: json.flag('has_mine'),
        hasHistory: json.flag('history'),
        alerts: json.flag('alerts'),
        followCount: json.integer('follow_count') ?? 0,
        buyerName: json.object('filters')?.text('buyer_name'),
      );

  static PurchaseHistory history(Json json) => PurchaseHistory(
        paid: json.flag('paid'),
        same: json['same'] != false,
        count: json.integer('count') ?? 0,
        firstYear: json.integer('first_year'),
        minPrice: json.number('price_min'),
        maxPrice: json.number('price_max'),
        leader: switch (json.object('leader')) {
          final row? => (name: row.text('name') ?? '', won: row.integer('won') ?? 0),
          null => null,
        },
        buyerKey: json.text('buyer_key'),
        tenderCount: json.integer('tenders') ?? 0,
        purchases: [
          for (final row in json.objects('items'))
            PastPurchase(
              title: row.text('name') ?? '',
              date: _day(row['date']),
              tenderId: row.flag('outside') ? null : row.text('event_id'),
              externalUrl: row.text('etender_url'),
              winnerName: row.text('winner'),
              winnerKey: row.text('winner_key'),
              winnerHasProfile: row.flag('winner_known'),
              price: row.number('price'),
              currency: row.text('currency') ?? '',
              diffPct: row.number('diff_pct'),
              fromContract: row.flag('contract'),
            ),
        ],
      );

  static ContractPage contracts(Json json) => ContractPage(
        items: json.objects('items').map(_contract).toList(growable: false),
        total: json.integer('total') ?? 0,
        page: json.integer('page') ?? 1,
        pages: json.integer('pages') ?? 1,
        access: IntelAccess(paid: json.flag('paid'), freeDays: json.integer('free_days') ?? 30),
        ready: json['ready'] != false,
        ending: json.text('view') == 'ending',
        full: json['full'] != false,
        judged: json['judged'] != false,
        sum: json.number('sum'),
        withoutTender: json.integer('without') ?? 0,
        kinds: _counts(json, 'kinds', _kindOf),
        reasons: _counts(json, 'whys', _reasonOf),
        endingDays: json.integer('ending_days') ?? 60,
        minAmount: json.integer('min_amount') ?? 0,
        letter: json['letter'] == null ? null : json.flag('letter'),
        hasMine: json.flag('has_mine'),
        corrected: switch (json.object('corrected')) {
          final Json fixed when fixed.isNotEmpty => fixed.values.join(', '),
          _ => null,
        },
      );

  static PlanLine _line(Json row) => PlanLine(
        id: row.integer('id') ?? 0,
        title: row.text('name') ?? '',
        state: switch (row.text('state')) {
          'new' => PlanState.added,
          'late' => PlanState.late,
          'announced' => PlanState.announced,
          'gone' => PlanState.gone,
          _ => PlanState.planned,
        },
        month: _month(row['planned_month']),
        method: _methodOf(row.integer('event_type')),
        category: CategoryNames.tryParse(row['category']),
        amount: row.number('amount'),
        buyerName: row.text('buyer_name'),
        buyerKey: row.text('buyer_key'),
        buyerHasProfile: row.flag('buyer_profile'),
        addedAt: _day(row['added_at']),
        tenderId: row.flag('outside') ? null : row.text('event_id'),
        externalUrl: row.text('etender_url'),
        followed: row.flag('followed'),
        canFollow: row.flag('can_follow'),
      );

  static PlanTile? _tile(Json row) {
    final kind = switch (row.text('key')) {
      'mine' => PlanTileKind.mine,
      'open' => PlanTileKind.openToAll,
      'added' => PlanTileKind.added,
      'buyers' => PlanTileKind.buyers,
      _ => null,
    };
    return kind == null
        ? null
        : PlanTile(
            kind: kind,
            count: row.integer('count') ?? 0,
            days: row.integer('days'),
            selected: row.flag('on'),
            enabled: row['change'] != null,
          );
  }

  static Contract _contract(Json row) => Contract(
        id: row.integer('id') ?? 0,
        title: row.text('name'),
        kind: _kindOf(row.text('kind')) ?? ContractKind.other,
        withoutTender: row.flag('without_tender'),
        amount: row.number('amount'),
        currency: row.text('currency') ?? '',
        signedOn: _day(row['contract_date']),
        endsOn: _day(row['expire_date']),
        daysLeft: row.integer('days_left'),
        category: CategoryNames.tryParse(row['category']),
        buyerName: row.text('buyer_name'),
        buyerKey: row.text('buyer_key'),
        buyerHasProfile: row.flag('buyer_profile'),
        supplierName: row.text('supplier_name'),
        supplierKey: row.text('supplier_key'),
        supplierHasProfile: row.flag('supplier_profile'),
        tenderId: row.flag('outside') ? null : row.text('event_id'),
        externalUrl: row.text('etender_url'),
        renewal: _renewal(row),
      );

  static Renewal? _renewal(Json row) {
    final why = row.object('why');
    final reason = _reasonOf(why?.text('key'));
    if (why == null || reason == null) return null;
    final plan = why.object('plan');
    return Renewal(
      reason: reason,
      expected: _month(row['expected']),
      tenderId: why.text('tender_id'),
      deadline: ServerTime.baku(why['deadline']),
      plan: plan == null
          ? null
          : PlanFilter(year: plan.integer('year'), month: plan.integer('month'), buyerKey: plan.text('buyer_key')),
      years: [for (final year in why['years'] as List<dynamic>? ?? const []) if (year is num) year.toInt()],
      everyMonths: why.integer('every'),
    );
  }

  static Map<K, int> _counts<K>(Json json, String field, K? Function(String? key) parse) => {
        for (final row in json.objects(field)) ?parse(row.text('key')): row.integer('count') ?? 0,
      };

  static PlanMethod? _methodOf(int? code) {
    for (final MapEntry(:key, :value) in planMethodCodes.entries) {
      if (value == code) return key;
    }
    return null;
  }

  /// `null` — "Hamısı" düyməsi.
  static ContractKind? _kindOf(String? name) {
    for (final MapEntry(:key, :value) in contractKindNames.entries) {
      if (value == name) return key;
    }
    return null;
  }

  static RenewalReason? _reasonOf(String? name) => RenewalReason.values.asNameMap()[name];

  /// "2027-01" → yanvarın ilk günü.
  static DateTime? _month(Object? raw) => raw == null ? null : DateTime.tryParse('$raw-01');

  /// Yalnız tarix: saat qurşağı onu dəyişməməlidir.
  static DateTime? _day(Object? raw) {
    final text = raw?.toString().trim() ?? '';
    return text.length < 10 ? null : DateTime.tryParse(text.substring(0, 10));
  }
}
