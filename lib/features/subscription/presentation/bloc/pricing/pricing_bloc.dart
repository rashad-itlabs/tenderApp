import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../domain/entities/plan_terms.dart';
import '../../../domain/entities/price_seen.dart';
import '../../../domain/entities/subscription.dart';
import '../../../domain/entities/subscription_plan.dart';
import '../../../domain/repositories/subscription_repository.dart';

part 'pricing_event.dart';
part 'pricing_state.dart';

class PricingBloc extends Bloc<PricingEvent, PricingState> {
  PricingBloc(this._repository, {this.seenAfter = const Duration(seconds: 1)}) : super(const PricingState()) {
    on<PricingStarted>(_onStarted, transformer: restartable());
    on<PricingPeriodChanged>((e, emit) => emit(state.copyWith(period: e.period)));
    on<PricingPlanSelected>((e, emit) => emit(state.copyWith(selected: e.plan)));
  }

  final SubscriptionRepository _repository;

  /// Paketlər bu qədər göründükdən sonra serverə `pricing_view` gedir (ekran hər açılanda bir dəfə).
  final Duration seenAfter;
  Timer? _seen;
  /// [close] çağırılıb: bloc sorğunu hələ ləğv etməmiş gələn cavab da taymer qurmasın.
  bool _closing = false;

  Future<void> _onStarted(PricingStarted event, Emitter<PricingState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading));
    final (plans, current, terms) = await (_repository.getPlans(), _repository.getCurrent(), _repository.getTerms()).wait;
    // Cavab gələnə qədər ekran bağlanıb və ya yenidən yüklənir: bu cavab heç nə göstərmir, hadisə də göndərmir.
    if (emit.isDone || _closing) return;
    final list = plans.valueOrNull;
    if (list == null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: plans.failureOrNull));
      return;
    }
    final sub = current.valueOrNull;
    // Şərtlər oxunmasa da paketlər göstərilir: qalan günlər haqqında qeyd sadəcə çıxmır.
    final planTerms = terms.valueOrNull ?? const PlanTerms();
    emit(PricingState(
      status: LoadStatus.success,
      plans: list,
      current: sub,
      terms: planTerms,
      period: sub?.period ?? BillingPeriod.monthly,
      selected: _suggest(list, sub) ?? _pro(list),
    ));
    // Komanda üzvü paketləri görmür: rəhbərin paketidir.
    if (!planTerms.teamMember) _seen ??= Timer(seenAfter, () => _repository.track(const PriceSeen.plans()));
  }

  static PlanCode _pro(List<SubscriptionPlan> plans) =>
      plans.isEmpty || plans.any((p) => p.code == PlanCode.pro) ? PlanCode.pro : plans.first.code;

  /// Cari paketdən bir pillə yuxarını təklif edir; pulsuz günlərdə Pro-nu.
  static PlanCode? _suggest(List<SubscriptionPlan> plans, Subscription? current) {
    if (current == null || current.isTrial) return null;
    final index = plans.indexWhere((p) => p.code == current.plan.code);
    if (index < 0) return null;
    return plans[(index + 1).clamp(0, plans.length - 1)].code;
  }

  @override
  Future<void> close() {
    _closing = true;
    _seen?.cancel();
    return super.close();
  }
}
