import '../../../../core/errors/failure.dart';
import '../../../../core/utils/json_x.dart';
import '../../../../core/utils/server_time.dart';
import '../../domain/entities/payment.dart';
import '../../domain/entities/subscription_plan.dart';

extension PaymentMethodApi on PaymentMethod {
  String get apiCode => switch (this) {
        PaymentMethod.bankCard => 'DC',
        PaymentMethod.portmanatWallet => 'AC',
        PaymentMethod.portmanatCode => 'PC',
      };
}

class PaymentModel {
  const PaymentModel({
    required this.orderId,
    required this.plan,
    required this.period,
    required this.amount,
    required this.status,
    this.method,
    this.createdAt,
    this.paidAt,
  });

  factory PaymentModel.fromJson(Json json) => PaymentModel(
        orderId: json['order_id'].toString(),
        plan: PlanCode.fromKey(json.text('plan_key') ?? ''),
        period: BillingPeriod.fromKey(json.text('billing_cycle')),
        amount: json.number('amount') ?? 0,
        status: switch (json.text('status')) {
          'completed' => PaymentStatus.completed,
          'failed' => PaymentStatus.failed,
          _ => PaymentStatus.pending,
        },
        method: PaymentMethod.values.where((m) => m.apiCode == json.text('payment_method')).firstOrNull,
        createdAt: ServerTime.utc(json['created_at']),
        paidAt: ServerTime.utc(json['paid_at']),
      );

  final String orderId;
  final PlanCode plan;
  final BillingPeriod period;
  final double amount;
  final PaymentStatus status;
  final PaymentMethod? method;
  final DateTime? createdAt;
  final DateTime? paidAt;

  Payment toEntity() => Payment(
        orderId: orderId,
        plan: plan,
        period: period,
        amount: amount,
        status: status,
        method: method,
        createdAt: createdAt,
        paidAt: paidAt,
      );
}

class PaymentOrderModel {
  const PaymentOrderModel({
    required this.orderId,
    required this.amount,
    required this.actionUrl,
    required this.fields,
  });

  factory PaymentOrderModel.fromJson(Json json) {
    final actionUrl = json.text('action_url') ?? '';
    // Ödəniş forması yalnız şifrələnmiş ünvana göndərilir.
    if (Uri.tryParse(actionUrl)?.scheme != 'https') throw const AppException(FailureCode.server);
    return PaymentOrderModel(
      orderId: json['order_id'].toString(),
      amount: json.number('amount') ?? 0,
      actionUrl: actionUrl,
      fields: {
        for (final MapEntry(:key, :value) in (json.object('fields') ?? const {}).entries) key: '${value ?? ''}',
      },
    );
  }

  final String orderId;
  final double amount;
  final String actionUrl;
  final Map<String, String> fields;

  PaymentOrder toEntity() => PaymentOrder(orderId: orderId, amount: amount, actionUrl: actionUrl, fields: fields);
}
