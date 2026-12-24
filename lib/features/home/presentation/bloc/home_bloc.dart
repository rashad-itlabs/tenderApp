import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure.dart';
import '../../../categories/domain/repositories/category_repository.dart';
import '../../../subscription/domain/entities/plan_terms.dart';
import '../../../subscription/domain/entities/subscription.dart';
import '../../../subscription/domain/repositories/subscription_repository.dart';
import '../../../tenders/domain/entities/tender.dart';
import '../../../tenders/domain/entities/tender_category.dart';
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

    final (stats, subscription, categories, watched, tenders, terms) = await (
      _tenders.getStats(),
      _subscriptions.getCurrent(),
      _categories.getCategories(),
      _categories.getWatched(),
      _tenders.getRecommended(limit: recommendedCount),
      _subscriptions.getTerms(),
    ).wait;

    final failure = stats.failureOrNull ?? categories.failureOrNull ?? watched.failureOrNull;
    if (failure != null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: failure));
      return;
    }

    final watchedCodes = watched.valueOrNull!.codes;
    final tendersFailure = tenders.failureOrNull;
    // Paketsiz istifadəçiyə də statistika və kateqoriyalar göstərilir.
    final locked = tendersFailure?.code == FailureCode.subscriptionRequired;

    emit(HomeState(
      status: tenders.isOk || locked ? LoadStatus.success : LoadStatus.failure,
      stats: stats.valueOrNull,
      subscription: subscription.valueOrNull,
      terms: terms.valueOrNull ?? const PlanTerms(),
      watched: categories.valueOrNull!.where((c) => watchedCodes.contains(c.code)).toList(),
      tenders: tenders.valueOrNull ?? const [],
      tendersLocked: locked,
      failure: tendersFailure,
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
