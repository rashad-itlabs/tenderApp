import 'package:equatable/equatable.dart';

import 'subscription_plan.dart';

class Subscription extends Equatable {
  const Subscription({
    required this.plan,
    required this.period,
    required this.startedAt,
    required this.expiresAt,
    this.isTrial = false,
  });

  final SubscriptionPlan plan;
  final BillingPeriod period;
  final DateTime startedAt;
  final DateTime expiresAt;

  /// Yeni hesabın pulsuz günləri: paketin adı və qiyməti göstərilmir,
  /// "7 pulsuz gün", son gün və paket seçmə düyməsi göstərilir.
  final bool isTrial;

  bool isActiveAt(DateTime now) => expiresAt.isAfter(now);

  int daysLeft(DateTime now) => expiresAt.difference(now).inHours <= 0 ? 0 : (expiresAt.difference(now).inHours / 24).ceil();

  int daysUsed(DateTime now) => now.difference(startedAt).inDays.clamp(0, totalDays);

  int get totalDays => expiresAt.difference(startedAt).inDays;

  double progress(DateTime now) => totalDays == 0 ? 1 : (daysUsed(now) / totalDays).clamp(0, 1).toDouble();

  @override
  List<Object?> get props => [plan, period, startedAt, expiresAt, isTrial];
}
