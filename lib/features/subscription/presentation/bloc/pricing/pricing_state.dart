part of 'pricing_bloc.dart';

final class PricingState extends Equatable {
  const PricingState({
    this.status = LoadStatus.initial,
    this.plans = const [],
    this.current,
    this.terms = const PlanTerms(),
    this.period = BillingPeriod.monthly,
    this.selected = PlanCode.pro,
    this.failure,
  });

  final LoadStatus status;
  final List<SubscriptionPlan> plans;
  final Subscription? current;

  /// Komanda üzvüdürmü və indi ödənilən paketin qalan günləri.
  final PlanTerms terms;
  final BillingPeriod period;
  final PlanCode selected;
  final Failure? failure;

  /// Pulsuz günlərdə heç bir paket "cari" deyil: üçü də alına bilər.
  bool isCurrent(PlanCode code) {
    final sub = current;
    return sub != null && !sub.isTrial && sub.plan.code == code && sub.period == period;
  }

  bool get isTrial => current?.isTrial ?? false;

  /// İndi ödəsə, pulsuz günləri itmir (`days_kept`).
  bool get trialKept => isTrial && terms.free.isNotEmpty;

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
      terms: terms,
      period: period ?? this.period,
      selected: selected ?? this.selected,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, plans, current, terms, period, selected, failure];
}
