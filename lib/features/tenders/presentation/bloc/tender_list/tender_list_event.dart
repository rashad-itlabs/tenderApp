part of 'tender_list_bloc.dart';

sealed class TenderListEvent extends Equatable {
  const TenderListEvent();

  @override
  List<Object?> get props => [];
}

final class TenderListStarted extends TenderListEvent {
  const TenderListStarted();
}

final class TenderListQueryChanged extends TenderListEvent {
  const TenderListQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class TenderListQuickFilterChanged extends TenderListEvent {
  const TenderListQuickFilterChanged(this.quick);

  final QuickFilter quick;

  @override
  List<Object?> get props => [quick];
}

final class TenderListSortChanged extends TenderListEvent {
  const TenderListSortChanged(this.sort);

  final TenderSort sort;

  @override
  List<Object?> get props => [sort];
}

/// Filtr pəncərəsindən qayıdan nəticə.
final class TenderListFiltersApplied extends TenderListEvent {
  const TenderListFiltersApplied(this.filter);

  final TenderFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// Ana səhifədəki kateqoriya chip-indən keçid.
final class TenderListCategoryOpened extends TenderListEvent {
  const TenderListCategoryOpened(this.category);

  final CategoryCode category;

  @override
  List<Object?> get props => [category];
}

final class TenderListRefreshed extends TenderListEvent {
  const TenderListRefreshed({this.completer});

  final Completer<void>? completer;
}

final class TenderListNextPageRequested extends TenderListEvent {
  const TenderListNextPageRequested();
}

enum TenderListUiRequest { search, filters }

/// Başqa ekrandan (ana səhifə) axtarışı və ya filtrləri açmaq istəyi.
final class TenderListUiRequested extends TenderListEvent {
  const TenderListUiRequested(this.request);

  final TenderListUiRequest request;

  @override
  List<Object?> get props => [request];
}
