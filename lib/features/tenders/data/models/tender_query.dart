import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/tender.dart';
import '../../domain/entities/tender_filter.dart';
import 'category_names.dart';

/// [TenderFilter]-i `GET /api/tenders` parametrlərinə çevirir.
abstract final class TenderQuery {
  static Map<String, String> fromFilter(TenderFilter f, {int page = 1, int pageSize = AppConstants.pageSize}) {
    final period = _narrower(f.period, _quickPeriod(f.quick));
    final status = f.status != DeadlineStatus.all
        ? f.status
        : f.quick == QuickFilter.active
            ? DeadlineStatus.activeOnly
            : DeadlineStatus.all;
    return {
      if (f.query.trim().isNotEmpty) 'search': f.query.trim(),
      if (f.categories.isNotEmpty) 'category': CategoryNames.join(f.categories),
      'publish_period': ?_period(period),
      'status': ?_status(status),
      if (f.budgetMin > 0) 'min_budget': f.budgetMin.round().toString(),
      if (f.budgetMax < AppConstants.budgetFilterMax) 'max_budget': f.budgetMax.round().toString(),
      if (f.quick == QuickFilter.withBudget) 'budget_only': '1',
      if (f.types.isNotEmpty) 'event_type': f.types.expand(_eventTypes).join(','),
      'sort': _sort(f.sort),
      'page': '$page',
      'page_size': '$pageSize',
    };
  }

  /// Yalnız `total_items` lazım olanda. Server 1-ci səhifəni istifadəçi axtarışı
  /// kimi statistikaya yazır, ona görə 2-ci səhifə istənilir.
  static Map<String, String> count(TenderFilter f) => fromFilter(f, page: 2, pageSize: 1);

  /// etender-in satınalma növləri (`event_type`).
  static ProcurementType? typeOf(int? eventType) => switch (eventType) {
        1 || 2 || 6 || 7 => ProcurementType.open,
        3 => ProcurementType.openTwoStage,
        4 => ProcurementType.quotation,
        5 => ProcurementType.proposals,
        _ => null,
      };

  static List<int> _eventTypes(ProcurementType type) => switch (type) {
        ProcurementType.open => const [1, 2, 6, 7],
        ProcurementType.openTwoStage => const [3],
        ProcurementType.quotation => const [4],
        ProcurementType.proposals => const [5],
      };

  static PublishedPeriod _quickPeriod(QuickFilter quick) => switch (quick) {
        QuickFilter.today => PublishedPeriod.today,
        QuickFilter.last3 => PublishedPeriod.last3,
        QuickFilter.last7 => PublishedPeriod.last7,
        _ => PublishedPeriod.all,
      };

  /// Sürətli chip və filtr pəncərəsi birlikdə seçilibsə, daha qısa müddət götürülür.
  static PublishedPeriod _narrower(PublishedPeriod a, PublishedPeriod b) {
    if (a == PublishedPeriod.all) return b;
    if (b == PublishedPeriod.all) return a;
    return a.index < b.index ? a : b;
  }

  static String? _period(PublishedPeriod period) => switch (period) {
        PublishedPeriod.all => null,
        PublishedPeriod.today => 'today',
        PublishedPeriod.last3 => '3d',
        PublishedPeriod.last7 => '7d',
        PublishedPeriod.last30 => '30d',
      };

  static String? _status(DeadlineStatus status) => switch (status) {
        DeadlineStatus.all => null,
        DeadlineStatus.activeOnly => 'active',
        DeadlineStatus.urgent => 'ending_soon',
        DeadlineStatus.endingIn7 => 'ending_7d',
        DeadlineStatus.expired => 'ended',
      };

  static String _sort(TenderSort sort) => switch (sort) {
        TenderSort.newest => 'newest',
        TenderSort.endingSoon => 'deadline_asc',
        TenderSort.budgetDesc => 'budget_desc',
        TenderSort.budgetAsc => 'budget_asc',
        TenderSort.oldest => 'oldest',
      };
}
