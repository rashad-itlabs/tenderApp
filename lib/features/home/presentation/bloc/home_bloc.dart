import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure.dart';
import '../../../categories/domain/repositories/category_repository.dart';
import '../../../subscription/domain/entities/subscription.dart';
import '../../../subscription/domain/repositories/subscription_repository.dart';
import '../../../tenders/domain/entities/tender.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../../tenders/domain/entities/tender_filter.dart';
import '../../../tenders/domain/entities/tender_stats.dart';
import '../../../tenders/domain/repositories/tender_repository.dart';

part 'home_event.dart';
part 'home_state.dart';

/// Ana səhifə: statistika, cari paket, izlənən kateqoriyalar və tövsiyə olunan tenderlər.
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._tenders, this._subscriptions, this._categories) : super(const HomeState()) {
    on<HomeStarted>((e, emit) => _load(emit, silent: false), transformer: droppable());
    on<HomeRefreshed>(
      (e, emit) => _load(emit, silent: true).whenComplete(() => e.completer?.complete()),
      transformer: restartable(),
    );
    // Paket və ya kateqoriyalar başqa ekranda dəyişəndə səssiz yenilənir.
    _changes = [
      _subscriptions.changes.listen((_) => add(const HomeRefreshed())),
      _categories.changes.listen((_) => add(const HomeRefreshed())),
    ];
  }

  static const recommendedCount = 5;

  final TenderRepository _tenders;
  final SubscriptionRepository _subscriptions;
  final CategoryRepository _categories;
  late final List<StreamSubscription<void>> _changes;

  Future<void> _load(Emitter<HomeState> emit, {required bool silent}) async {
    if (!silent || state.status != LoadStatus.success) emit(state.copyWith(status: LoadStatus.loading));

    final (stats, subscription, categories, watched) = await (
      _tenders.getStats(),
      _subscriptions.getCurrent(),
      _categories.getCategories(),
      _categories.getWatched(),
    ).wait;

    final failure = stats.failureOrNull ?? categories.failureOrNull ?? watched.failureOrNull;
    if (failure != null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: failure));
      return;
    }

    final watchedCodes = watched.valueOrNull!;
    final filter = TenderFilter(
      categories: watchedCodes,
      status: DeadlineStatus.activeOnly,
      sort: TenderSort.newest,
    );
    final tenders = await _tenders.getTenders(filter, pageSize: recommendedCount);

    emit(HomeState(
      status: tenders.isOk ? LoadStatus.success : LoadStatus.failure,
      stats: stats.valueOrNull,
      subscription: subscription.valueOrNull,
      watched: categories.valueOrNull!.where((c) => watchedCodes.contains(c.code)).toList(),
      tenders: tenders.valueOrNull?.items ?? const [],
      failure: tenders.failureOrNull,
    ));
  }

  @override
  Future<void> close() async {
    for (final s in _changes) {
      await s.cancel();
    }
    return super.close();
  }
}
