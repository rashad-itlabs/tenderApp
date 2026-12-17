import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/status.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../domain/entities/company.dart';
import '../../../domain/entities/intel.dart';
import '../../../domain/entities/past_tender.dart';

part 'intel_list_event.dart';
part 'intel_list_state.dart';

typedef PastTendersBloc = IntelListBloc<PastTender, PastTenderFilter>;
typedef CompetitorsBloc = IntelListBloc<Competitor, CompanyFilter<CompetitorSort>>;
typedef BuyersBloc = IntelListBloc<Buyer, CompanyFilter<BuyerSort>>;

typedef IntelPageLoader<T, F> = Future<Result<IntelPage<T>>> Function(F filter, int page);

/// "Kəşfiyyat" siyahıları: axtarış, filtr, səhifələmə.
class IntelListBloc<T, F extends IntelFilter<F>> extends Bloc<IntelListEvent<F>, IntelListState<T, F>> {
  IntelListBloc(this._load, F filter, {Stream<void>? accessChanges}) : super(IntelListState(filter: filter)) {
    on<IntelListRefreshed<F>>(_onRefreshed, transformer: restartable());
    on<IntelListQueryChanged<F>>(_onQueryChanged, transformer: restartable());
    on<IntelListFilterChanged<F>>((e, emit) => _reload(emit, e.filter));
    on<IntelListNextPageRequested<F>>(_onNextPage, transformer: droppable());
    // Paket alınanda bütün arxiv açılır.
    _accessChanges = accessChanges?.listen((_) => add(IntelListRefreshed<F>()));
  }

  final IntelPageLoader<T, F> _load;
  late final StreamSubscription<void>? _accessChanges;

  /// Köhnə sorğuların cavabı yenisinin üstünə yazılmasın deyə.
  int _requestId = 0;

  Future<void> _onRefreshed(IntelListRefreshed<F> event, Emitter<IntelListState<T, F>> emit) async {
    await _reload(emit, state.filter);
    event.completer?.complete();
  }

  Future<void> _onQueryChanged(IntelListQueryChanged<F> event, Emitter<IntelListState<T, F>> emit) async {
    await Future<void>.delayed(AppConstants.searchDebounce);
    final query = event.query.trim();
    // Eyni mətn yalnız cavabı gəlibsə buraxılır: yeni hərf əvvəlki sorğunu dayandırır.
    if (emit.isDone || (query == state.filter.query && state.status != LoadStatus.loading)) return;
    await _reload(emit, state.filter.withQuery(query));
  }

  Future<void> _reload(Emitter<IntelListState<T, F>> emit, F filter) async {
    final id = ++_requestId;
    emit(state.copyWith(filter: filter, status: LoadStatus.loading, loadingMore: false));
    final result = await _load(filter, 1);
    if (id != _requestId || emit.isDone) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(status: LoadStatus.success, items: value.items, page: value),
      Err(:final failure) => state.copyWith(status: LoadStatus.failure, failure: failure),
    });
  }

  Future<void> _onNextPage(IntelListNextPageRequested<F> event, Emitter<IntelListState<T, F>> emit) async {
    final page = state.page;
    if (page == null || !page.hasMore || state.status != LoadStatus.success) return;
    final id = _requestId;
    emit(state.copyWith(loadingMore: true));
    final result = await _load(state.filter, page.page + 1);
    if (id != _requestId) return;
    emit(switch (result) {
      Ok(:final value) => state.copyWith(loadingMore: false, items: [...state.items, ...value.items], page: value),
      Err() => state.copyWith(loadingMore: false),
    });
  }

  @override
  Future<void> close() async {
    await _accessChanges?.cancel();
    return super.close();
  }
}
