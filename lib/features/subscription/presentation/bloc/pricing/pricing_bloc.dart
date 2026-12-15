import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../domain/entities/subscription.dart';
import '../../../domain/entities/subscription_plan.dart';
import '../../../domain/repositories/subscription_repository.dart';

part 'pricing_event.dart';
part 'pricing_state.dart';

class PricingBloc extends Bloc<PricingEvent, PricingState> {
  PricingBloc(this._repository) : super(const PricingState()) {
    on<PricingStarted>(_onStarted, transformer: restartable());
    on<PricingPeriodChanged>((e, emit) => emit(state.copyWith(period: e.period)));
    on<PricingPlanSelected>((e, emit) => emit(state.copyWith(selected: e.plan)));
  }

  final SubscriptionRepository _repository;

  Future<void> _onStarted(PricingStarted event, Emitter<PricingState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading));
    final (plans, current) = await (_repository.getPlans(), _repository.getCurrent()).wait;
    final list = plans.valueOrNull;
    if (list == null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: plans.failureOrNull));
      return;
    }
    final sub = current.valueOrNull;
    final popular = list.where((p) => p.isPopular).firstOrNull ?? list.first;
    emit(PricingState(
      status: LoadStatus.success,
      plans: list,
      current: sub,
      period: sub?.period ?? BillingPeriod.monthly,
      selected: _suggest(list, sub) ?? popular.code,
    ));
  }

  /// Cari paketdən bir pillə yuxarını təklif edir.
  static PlanCode? _suggest(List<SubscriptionPlan> plans, Subscription? current) {
    if (current == null) return null;
    final index = plans.indexWhere((p) => p.code == current.plan.code);
    if (index < 0) return null;
    return plans[(index + 1).clamp(0, plans.length - 1)].code;
  }
}
