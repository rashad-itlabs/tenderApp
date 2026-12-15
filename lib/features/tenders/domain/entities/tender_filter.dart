import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_constants.dart';
import 'tender.dart';
import 'tender_category.dart';

enum PublishedPeriod { all, today, last3, last7, last30 }

enum DeadlineStatus { all, activeOnly, urgent, endingIn7, expired }

enum TenderSort { newest, endingSoon, budgetDesc, budgetAsc, oldest }

/// Siyahının üstündəki sürətli chip-lər.
enum QuickFilter { all, active, last3, today, last7, withBudget }

class TenderFilter extends Equatable {
  const TenderFilter({
    this.query = '',
    this.categories = const {},
    this.period = PublishedPeriod.all,
    this.status = DeadlineStatus.all,
    this.budgetMin = 0,
    this.budgetMax = AppConstants.budgetFilterMax,
    this.types = const {},
    this.sort = TenderSort.newest,
    this.quick = QuickFilter.all,
  });

  final String query;
  final Set<CategoryCode> categories;
  final PublishedPeriod period;
  final DeadlineStatus status;
  final double budgetMin;

  /// [AppConstants.budgetFilterMax] — yuxarı hədd yoxdur.
  final double budgetMax;
  final Set<ProcurementType> types;
  final TenderSort sort;
  final QuickFilter quick;

  bool get hasBudgetRange => budgetMin > 0 || budgetMax < AppConstants.budgetFilterMax;

  /// Filtr pəncərəsində seçilmiş bölmələrin sayı (nişan üçün).
  int get activeCount =>
      (categories.isNotEmpty ? 1 : 0) +
      (period != PublishedPeriod.all ? 1 : 0) +
      (status != DeadlineStatus.all ? 1 : 0) +
      (hasBudgetRange ? 1 : 0) +
      (types.isNotEmpty ? 1 : 0);

  /// Axtarış, sıralama və sürətli filtri saxlayıb, pəncərə filtrlərini sıfırlayır.
  TenderFilter clearSheet() => TenderFilter(query: query, sort: sort, quick: quick);

  TenderFilter copyWith({
    String? query,
    Set<CategoryCode>? categories,
    PublishedPeriod? period,
    DeadlineStatus? status,
    double? budgetMin,
    double? budgetMax,
    Set<ProcurementType>? types,
    TenderSort? sort,
    QuickFilter? quick,
  }) {
    return TenderFilter(
      query: query ?? this.query,
      categories: categories ?? this.categories,
      period: period ?? this.period,
      status: status ?? this.status,
      budgetMin: budgetMin ?? this.budgetMin,
      budgetMax: budgetMax ?? this.budgetMax,
      types: types ?? this.types,
      sort: sort ?? this.sort,
      quick: quick ?? this.quick,
    );
  }

  @override
  List<Object?> get props => [query, categories, period, status, budgetMin, budgetMax, types, sort, quick];
}
