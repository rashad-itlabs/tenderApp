import 'package:equatable/equatable.dart';

import 'subscription_plan.dart';

class Subscription extends Equatable {
  const Subscription({
    required this.plan,
    required this.period,
    required this.startedAt,
    required this.expiresAt,
  });

  final SubscriptionPlan plan;
  final BillingPeriod period;
  final DateTime startedAt;
  final DateTime expiresAt;

  bool isActiveAt(DateTime now) => expiresAt.isAfter(now);

  int daysLeft(DateTime now) => expiresAt.difference(now).inHours <= 0 ? 0 : (expiresAt.difference(now).inHours / 24).ceil();

  int daysUsed(DateTime now) => now.difference(startedAt).inDays.clamp(0, totalDays);

  int get totalDays => expiresAt.difference(startedAt).inDays;

  double progress(DateTime now) => totalDays == 0 ? 1 : (daysUsed(now) / totalDays).clamp(0, 1).toDouble();

  @override
  List<Object?> get props => [plan, period, startedAt, expiresAt];
}

enum PaymentMethod { card, invoice }

class CardDetails extends Equatable {
  const CardDetails({required this.number, required this.expiry, required this.cvv});

  final String number;
  final String expiry;
  final String cvv;

  @override
  List<Object?> get props => [number, expiry, cvv];
}

class PaymentRequest extends Equatable {
  const PaymentRequest({required this.plan, required this.period, required this.method, this.card});

  final PlanCode plan;
  final BillingPeriod period;
  final PaymentMethod method;
  final CardDetails? card;

  @override
  List<Object?> get props => [plan, period, method, card];
}
