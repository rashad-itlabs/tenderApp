part of 'intel_list_bloc.dart';

final class IntelListState<T, F> extends Equatable {
  const IntelListState({
    required this.filter,
    this.status = LoadStatus.initial,
    this.items = const [],
    this.page,
    this.loadingMore = false,
    this.failure,
  });

  final F filter;
  final LoadStatus status;

  /// Yüklənmiş bütün səhifələrin sətirləri.
  final List<T> items;

  /// Son gələn səhifə: ümumi say, hesabın çıxışı, yekunlar.
  final IntelPage<T>? page;
  final bool loadingMore;
  final Failure? failure;

  bool get hasMore => page?.hasMore ?? false;

  IntelListState<T, F> copyWith({
    F? filter,
    LoadStatus? status,
    List<T>? items,
    IntelPage<T>? page,
    bool? loadingMore,
    Failure? failure,
  }) =>
      IntelListState(
        filter: filter ?? this.filter,
        status: status ?? this.status,
        items: items ?? this.items,
        page: page ?? this.page,
        loadingMore: loadingMore ?? this.loadingMore,
        failure: failure ?? this.failure,
      );

  @override
  List<Object?> get props => [filter, status, items, page, loadingMore, failure];
}
