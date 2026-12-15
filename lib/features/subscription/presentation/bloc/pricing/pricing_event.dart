part of 'pricing_bloc.dart';

sealed class PricingEvent extends Equatable {
  const PricingEvent();

  @override
  List<Object?> get props => [];
}

final class PricingStarted extends PricingEvent {
  const PricingStarted();
}

final class PricingPeriodChanged extends PricingEvent {
  const PricingPeriodChanged(this.period);

  final BillingPeriod period;

  @override
  List<Object?> get props => [period];
}

final class PricingPlanSelected extends PricingEvent {
  const PricingPlanSelected(this.plan);

  final PlanCode plan;

  @override
  List<Object?> get props => [plan];
}
