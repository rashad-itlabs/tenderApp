part of 'pricing_bloc.dart';

final class PricingState extends Equatable {
  const PricingState({
    this.status = LoadStatus.initial,
    this.plans = const [],
    this.current,
    this.period = BillingPeriod.monthly,
    this.selected = PlanCode.pro,
    this.failure,
  });

  final LoadStatus status;
  final List<SubscriptionPlan> plans;
  final Subscription? current;
  final BillingPeriod period;
  final PlanCode selected;
  final Failure? failure;

  bool isCurrent(PlanCode code) => current?.plan.code == code && current?.period == period;

  PricingState copyWith({
    LoadStatus? status,
    BillingPeriod? period,
    PlanCode? selected,
    Failure? failure,
  }) {
    return PricingState(
      status: status ?? this.status,
      plans: plans,
      current: current,
      period: period ?? this.period,
      selected: selected ?? this.selected,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, plans, current, period, selected, failure];
}
