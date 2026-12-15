import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../categories/domain/repositories/category_repository.dart';
import '../../../domain/entities/tender.dart';
import '../../../domain/entities/tender_category.dart';
import '../../../domain/entities/tender_filter.dart';
import '../../../domain/repositories/tender_repository.dart';

part 'tender_filter_event.dart';
part 'tender_filter_state.dart';

/// Filtr pəncərəsi: qaralama filtr və nəticə sayının canlı hesablanması.
class TenderFilterBloc extends Bloc<TenderFilterEvent, TenderFilterState> {
  TenderFilterBloc(this._tenders, this._categories, TenderFilter initial)
      : super(TenderFilterState(draft: initial)) {
    on<TenderFilterStarted>(_onStarted);
    on<TenderFilterCategoryToggled>((e, emit) => _update(emit, state.draft.copyWith(categories: _toggle(state.draft.categories, e.code))));
    on<TenderFilterPeriodSelected>((e, emit) => _update(emit, state.draft.copyWith(period: e.period)));
    on<TenderFilterStatusSelected>((e, emit) => _update(emit, state.draft.copyWith(status: e.status)));
    on<TenderFilterBudgetChanged>((e, emit) => _update(emit, state.draft.copyWith(budgetMin: e.min, budgetMax: e.max)));
    on<TenderFilterTypeToggled>((e, emit) => _update(emit, state.draft.copyWith(types: _toggle(state.draft.types, e.type))));
    on<TenderFilterCleared>((e, emit) => _update(emit, state.draft.clearSheet()));
    on<TenderFilterAllCategoriesShown>((e, emit) => emit(state.copyWith(showAllCategories: true)));
    on<_TenderFilterCountRequested>(_onCount, transformer: restartable());
  }

  final TenderRepository _tenders;
  final CategoryRepository _categories;

  static Set<T> _toggle<T>(Set<T> set, T value) =>
      set.contains(value) ? ({...set}..remove(value)) : {...set, value};

  Future<void> _onStarted(TenderFilterStarted event, Emitter<TenderFilterState> emit) async {
    add(const _TenderFilterCountRequested(debounce: false));
    final result = await _categories.getCategories();
    final list = [...?result.valueOrNull]..sort((a, b) => b.tenderCount.compareTo(a.tenderCount));
    emit(state.copyWith(categories: list));
  }

  void _update(Emitter<TenderFilterState> emit, TenderFilter draft) {
    emit(state.copyWith(draft: draft, counting: true));
    add(const _TenderFilterCountRequested());
  }

  Future<void> _onCount(_TenderFilterCountRequested event, Emitter<TenderFilterState> emit) async {
    emit(state.copyWith(counting: true));
    if (event.debounce) await Future<void>.delayed(AppConstants.searchDebounce);
    final result = await _tenders.countTenders(state.draft);
    emit(state.copyWith(count: result.valueOrNull, counting: false));
  }
}
