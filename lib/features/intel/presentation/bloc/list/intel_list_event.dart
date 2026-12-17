part of 'intel_list_bloc.dart';

sealed class IntelListEvent<F> extends Equatable {
  const IntelListEvent();

  @override
  List<Object?> get props => [];
}

/// İlk yükləmə və yeniləmə.
final class IntelListRefreshed<F> extends IntelListEvent<F> {
  const IntelListRefreshed({this.completer});

  final Completer<void>? completer;
}

final class IntelListQueryChanged<F> extends IntelListEvent<F> {
  const IntelListQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Sıralama, dövr, filtr pəncərəsi.
final class IntelListFilterChanged<F> extends IntelListEvent<F> {
  const IntelListFilterChanged(this.filter);

  final F filter;

  @override
  List<Object?> get props => [filter];
}

final class IntelListNextPageRequested<F> extends IntelListEvent<F> {
  const IntelListNextPageRequested();
}
