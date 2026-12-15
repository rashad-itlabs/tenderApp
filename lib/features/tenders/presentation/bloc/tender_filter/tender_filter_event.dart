part of 'tender_filter_bloc.dart';

sealed class TenderFilterEvent extends Equatable {
  const TenderFilterEvent();

  @override
  List<Object?> get props => [];
}

final class TenderFilterStarted extends TenderFilterEvent {
  const TenderFilterStarted();
}

final class TenderFilterCategoryToggled extends TenderFilterEvent {
  const TenderFilterCategoryToggled(this.code);

  final CategoryCode code;

  @override
  List<Object?> get props => [code];
}

final class TenderFilterPeriodSelected extends TenderFilterEvent {
  const TenderFilterPeriodSelected(this.period);

  final PublishedPeriod period;

  @override
  List<Object?> get props => [period];
}

final class TenderFilterStatusSelected extends TenderFilterEvent {
  const TenderFilterStatusSelected(this.status);

  final DeadlineStatus status;

  @override
  List<Object?> get props => [status];
}

final class TenderFilterBudgetChanged extends TenderFilterEvent {
  const TenderFilterBudgetChanged(this.min, this.max);

  final double min;
  final double max;

  @override
  List<Object?> get props => [min, max];
}

final class TenderFilterTypeToggled extends TenderFilterEvent {
  const TenderFilterTypeToggled(this.type);

  final ProcurementType type;

  @override
  List<Object?> get props => [type];
}

final class TenderFilterCleared extends TenderFilterEvent {
  const TenderFilterCleared();
}

final class TenderFilterAllCategoriesShown extends TenderFilterEvent {
  const TenderFilterAllCategoriesShown();
}

final class _TenderFilterCountRequested extends TenderFilterEvent {
  const _TenderFilterCountRequested({this.debounce = true});

  final bool debounce;

  @override
  List<Object?> get props => [debounce];
}
