import 'package:equatable/equatable.dart';

import 'subscription_plan.dart';

/// Portmanat ödəniş üsulları. Kart məlumatı tətbiqdə yox, bankın səhifəsində yazılır.
enum PaymentMethod { bankCard, portmanatWallet, portmanatCode }

enum PaymentStatus { pending, completed, failed }

class PaymentRequest extends Equatable {
  const PaymentRequest({required this.plan, required this.period, required this.method});

  final PlanCode plan;
  final BillingPeriod period;
  final PaymentMethod method;

  @override
  List<Object?> get props => [plan, period, method];
}

/// Yaradılmış sifariş: [fields] gizli forma kimi [actionUrl] ünvanına göndərilir.
class PaymentOrder extends Equatable {
  const PaymentOrder({required this.orderId, required this.amount, required this.actionUrl, required this.fields});

  final String orderId;
  final double amount;
  final String actionUrl;
  final Map<String, String> fields;

  @override
  List<Object?> get props => [orderId, amount, actionUrl, fields];
}

/// Ödəniş tarixçəsinin sətri.
class Payment extends Equatable {
  const Payment({
    required this.orderId,
    required this.plan,
    required this.period,
    required this.amount,
    required this.status,
    this.method,
    this.createdAt,
    this.paidAt,
  });

  final String orderId;
  final PlanCode plan;
  final BillingPeriod period;
  final double amount;
  final PaymentStatus status;
  final PaymentMethod? method;
  final DateTime? createdAt;
  final DateTime? paidAt;

  @override
  List<Object?> get props => [orderId, plan, period, amount, status, method, createdAt, paidAt];
}
