import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/notice.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/result.dart';
import '../../../subscription/domain/entities/subscription.dart';
import '../../../subscription/domain/repositories/subscription_repository.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../domain/repositories/category_repository.dart';

part 'categories_event.dart';
part 'categories_state.dart';

/// İzlənən kateqoriyaların seçimi (paket limitinə görə).
class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  CategoriesBloc(this._categories, this._subscriptions) : super(const CategoriesState()) {
    on<CategoriesStarted>(_onStarted, transformer: restartable());
    on<CategoryToggled>(_onToggled);
    on<CategoriesSaved>(_onSaved, transformer: droppable());
  }

  final CategoryRepository _categories;
  final SubscriptionRepository _subscriptions;

  Future<void> _onStarted(CategoriesStarted event, Emitter<CategoriesState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading));
    final (categories, watched, subscription) =
        await (_categories.getCategories(), _categories.getWatched(), _subscriptions.getCurrent()).wait;
    final failure = categories.failureOrNull ?? watched.failureOrNull;
    if (failure != null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: failure));
      return;
    }
    emit(CategoriesState(
      status: LoadStatus.success,
      categories: categories.valueOrNull!,
      selected: watched.valueOrNull!.codes,
      initial: watched.valueOrNull!.codes,
      limit: watched.valueOrNull!.limit,
      subscription: subscription.valueOrNull,
    ));
  }

  void _onToggled(CategoryToggled event, Emitter<CategoriesState> emit) {
    final selected = {...state.selected};
    if (selected.contains(event.code)) {
      selected.remove(event.code);
    } else {
      if (state.isLimitReached) {
        emit(state.copyWith(message: Notice(CategoriesMessage.limitReached)));
        return;
      }
      selected.add(event.code);
    }
    emit(state.copyWith(selected: selected));
  }

  Future<void> _onSaved(CategoriesSaved event, Emitter<CategoriesState> emit) async {
    emit(state.copyWith(saveStatus: FormStatus.submitting));
    final result = await _categories.saveWatched(state.selected);
    switch (result) {
      case Ok():
        emit(state.copyWith(
          saveStatus: FormStatus.success,
          initial: state.selected,
          message: Notice(CategoriesMessage.saved),
        ));
      case Err(:final failure):
        emit(state.copyWith(saveStatus: FormStatus.failure, actionFailure: Notice(failure)));
    }
  }
}
