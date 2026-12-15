import 'package:equatable/equatable.dart';

import '../domain/entities/subscription_plan.dart';

/// Ödəniş ekranına ötürülən parametrlər.
class PaymentArgs extends Equatable {
  const PaymentArgs({required this.plan, required this.period, this.fromRegistration = false});

  final PlanCode plan;
  final BillingPeriod period;

  /// Qeydiyyatın 3-cü addımıdırsa, addım göstəricisi görünür.
  final bool fromRegistration;

  @override
  List<Object?> get props => [plan, period, fromRegistration];
}
