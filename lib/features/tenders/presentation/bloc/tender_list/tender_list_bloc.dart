import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/bloc/status.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../domain/entities/tender.dart';
import '../../../domain/entities/tender_category.dart';
import '../../../domain/entities/tender_filter.dart';
import '../../../domain/repositories/tender_repository.dart';

part 'tender_list_event.dart';
part 'tender_list_state.dart';

/// Canlı tenderlər: axtarış, sürətli filtrlər, sıralama, səhifələmə.
class TenderListBloc extends Bloc<TenderListEvent, TenderListState> {
  TenderListBloc(this._repository, {Stream<void>? accessChanges}) : super(const TenderListState()) {
    on<TenderListStarted>(_onStarted, transformer: droppable());
    on<TenderListQueryChanged>(_onQueryChanged, transformer: restartable());
    on<TenderListQuickFilterChanged>((e, emit) => _reload(emit, state.filter.copyWith(quick: e.quick)));
    on<TenderListSortChanged>((e, emit) => _reload(emit, state.filter.copyWith(sort: e.sort)));
    on<TenderListFiltersApplied>((e, emit) => _reload(emit, e.filter));
    on<TenderListCategoryOpened>(
      (e, emit) => _reload(emit, state.filter.clearSheet().copyWith(query: '', categories: {e.category})),
    );
    on<TenderListRefreshed>(_onRefreshed, transformer: restartable());
    on<TenderListNextPageRequested>(_onNextPage, transformer: droppable());
    on<TenderListUiRequested>((e, emit) => emit(state.copyWith(uiRequest: Notice(e.request))));
    // Paket alınanda siyahı açılır.
    _accessChanges = accessChanges?.listen((_) => add(const TenderListRefreshed()));
  }

  final TenderRepository _repository;
  late final StreamSubscription<void>? _accessChanges;

  /// Köhnə sorğuların cavabı yenisinin üstünə yazılmasın deyə.
  int _requestId = 0;

  Future<void> _onStarted(TenderListStarted event, Emitter<TenderListState> emit) async {
    if (state.status == LoadStatus.success) return;
    await Future.wait([_syncStats(emit), _reload(emit, state.filter)]);
  }

  Future<void> _onRefreshed(TenderListRefreshed event, Emitter<TenderListState> emit) async {
    await Future.wait([_syncStats(emit), _reload(emit, state.filter)]);
    event.completer?.complete();
  }

  Future<void> _onQueryChanged(TenderListQueryChanged event, Emitter<TenderListState> emit) async {
    final query = event.query.trim();
    // Eyni mətn yalnız cavabı gəlibsə buraxılır: yeni hərf əvvəlki sorğunu dayandırır.
    if (query == state.filter.query && state.status != LoadStatus.loading) return;
    await Future<void>.delayed(AppConstants.searchDebounce);
    await _reload(emit, state.filter.copyWith(query: query));
  }

  Future<void> _syncStats(Emitter<TenderListState> emit) async {
    final stats = await _repository.getStats();
    final synced = stats.valueOrNull?.lastSyncedAt;
    if (synced != null && !emit.isDone) emit(state.copyWith(lastSyncedAt: synced));
  }

  Future<void> _reload(Emitter<TenderListState> emit, TenderFilter filter) async {
    final id = ++_requestId;
    // Yarımçıq qalan növbəti səhifə artıq lazım deyil; `true` qalsa, səhifələmə dayanar.
    emit(state.copyWith(filter: filter, status: LoadStatus.loading, loadingMore: false));
    final result = await _repository.getTenders(filter);
    if (id != _requestId || emit.isDone) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(
          status: LoadStatus.success,
          tenders: value.items,
          total: value.total,
          page: value.page,
          hasMore: value.hasMore,
        ));
      case Err(:final failure):
        // Paketin müddəti bitibsə, əvvəlki nəticələr ekranda qalmamalıdır.
        final locked = failure.code == FailureCode.subscriptionRequired;
        emit(state.copyWith(
          status: LoadStatus.failure,
          failure: failure,
          tenders: locked ? const [] : null,
          total: locked ? 0 : null,
          hasMore: locked ? false : null,
        ));
    }
  }

  Future<void> _onNextPage(TenderListNextPageRequested event, Emitter<TenderListState> emit) async {
    if (!state.hasMore || state.loadingMore || state.status != LoadStatus.success) return;
    final id = _requestId;
    emit(state.copyWith(loadingMore: true));
    final result = await _repository.getTenders(state.filter, page: state.page + 1);
    if (id != _requestId) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(
          loadingMore: false,
          tenders: [...state.tenders, ...value.items],
          total: value.total,
          page: value.page,
          hasMore: value.hasMore,
        ));
      case Err():
        emit(state.copyWith(loadingMore: false));
    }
  }

  @override
  Future<void> close() async {
    await _accessChanges?.cancel();
    return super.close();
  }
}
