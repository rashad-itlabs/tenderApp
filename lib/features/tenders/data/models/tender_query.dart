import '../../domain/entities/tender_filter.dart';

/// [TenderFilter]-i API sorğu parametrlərinə çevirir:
/// `GET /tenders?q=..&categories=it,food&period=last7&sort=newest&page=1&page_size=10`
abstract final class TenderQuery {
  static Map<String, String> fromFilter(TenderFilter f, {int page = 1, int pageSize = 10}) => {
        if (f.query.trim().isNotEmpty) 'q': f.query.trim(),
        if (f.categories.isNotEmpty) 'categories': f.categories.map((e) => e.name).join(','),
        if (f.period != PublishedPeriod.all) 'period': f.period.name,
        if (f.status != DeadlineStatus.all) 'status': f.status.name,
        if (f.budgetMin > 0) 'budget_min': f.budgetMin.round().toString(),
        if (f.hasBudgetRange) 'budget_max': f.budgetMax.round().toString(),
        if (f.types.isNotEmpty) 'types': f.types.map((e) => e.name).join(','),
        if (f.quick != QuickFilter.all) 'quick': f.quick.name,
        'sort': f.sort.name,
        'page': '$page',
        'page_size': '$pageSize',
      };
}
