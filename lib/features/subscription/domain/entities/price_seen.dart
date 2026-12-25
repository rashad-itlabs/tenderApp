import 'package:equatable/equatable.dart';

import 'subscription_plan.dart';

/// `POST /api/pricing-event`: qiymətlər görüldü. Cavabı gözlənilmir.
class PriceSeen extends Equatable {
  /// Paket ekranı bir saniyə açıq qalıb (`pricing_view`).
  const PriceSeen.plans()
      : event = 'pricing_view',
        plan = null,
        period = null;

  /// Paketin ödəniş addımı açılıb (`pay_open`).
  const PriceSeen.payment(PlanCode this.plan, BillingPeriod this.period) : event = 'pay_open';

  final String event;
  final PlanCode? plan;
  final BillingPeriod? period;

  @override
  List<Object?> get props => [event, plan, period];
}
