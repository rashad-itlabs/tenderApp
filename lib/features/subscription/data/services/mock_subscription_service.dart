import 'dart:convert';

import '../../../../core/config/api_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/payment.dart';
import '../../domain/entities/plan_terms.dart';
import '../../domain/entities/price_seen.dart';
import '../../domain/entities/subscription_plan.dart';
import '../models/payment_models.dart';
import '../models/subscription_models.dart';
import 'subscription_service.dart';

/// Mock: ödəniş səhifəsi dərhal "uğurlu" qayıdır və sifariş tamamlanmış sayılır.
class MockSubscriptionService implements SubscriptionService {
  MockSubscriptionService(this._storage);

  final LocalStorage _storage;
  final List<PaymentModel> _payments = [];

  static const plans = [
    PlanModel(
      code: PlanCode.starter,
      monthlyPrice: 99,
      yearlyPrice: 999,
      yearlyListPrice: 1188,
      categoryLimit: 1,
    ),
    PlanModel(
      code: PlanCode.pro,
      monthlyPrice: 149,
      yearlyPrice: 1499,
      yearlyListPrice: 1788,
      categoryLimit: 3,
    ),
    PlanModel(
      code: PlanCode.enterprise,
      monthlyPrice: 299,
      yearlyPrice: 2999,
      yearlyListPrice: 3588,
      whatsapp: true,
    ),
  ];

  static PlanModel _plan(PlanCode code) => plans.firstWhere((p) => p.code == code);

  @override
  Future<List<PlanModel>> fetchPlans() async {
    await Future<void>.delayed(AppConstants.mockLatency * .6);
    return plans;
  }

  @override
  Future<SubscriptionModel?> fetchCurrent() async {
    await Future<void>.delayed(AppConstants.mockLatency * .5);
    final raw = _storage.getString(StorageKeys.mockSubscription);
    if (raw != null) {
      final json = jsonDecode(raw) as Json;
      return SubscriptionModel(
        plan: _plan(PlanCode.fromKey(json['plan'] as String)),
        period: BillingPeriod.fromKey(json['period'] as String),
        startedAt: DateTime.parse(json['started_at'] as String),
        expiresAt: DateTime.parse(json['expires_at'] as String),
        // Mock: `"trial": true` — yeni hesabın pulsuz günləri.
        trial: json['trial'] == true,
      );
    }
    if (_storage.getBool(StorageKeys.mockSeeded) ?? false) return null;

    // Demo hesab: 12 gün əvvəl alınmış Peşəkar paket.
    final now = DateTime.now();
    return _activate(
      PlanCode.pro,
      BillingPeriod.monthly,
      from: now.subtract(const Duration(days: 12)),
    );
  }

  Future<SubscriptionModel> _activate(PlanCode plan, BillingPeriod period, {required DateTime from}) async {
    final model = SubscriptionModel(
      plan: _plan(plan),
      period: period,
      startedAt: from,
      expiresAt: from.add(period.length),
    );
    await _storage.setString(
      StorageKeys.mockSubscription,
      jsonEncode({
        'plan': plan.name,
        'period': period.name,
        'started_at': model.startedAt.toIso8601String(),
        'expires_at': model.expiresAt.toIso8601String(),
      }),
    );
    await _storage.setBool(StorageKeys.mockSeeded, value: true);
    return model;
  }

  @override
  Future<List<PaymentModel>> fetchPayments() async {
    await Future<void>.delayed(AppConstants.mockLatency * .5);
    if (_payments.isEmpty) {
      final current = await fetchCurrent();
      if (current != null) _addPayment('1000245', current.plan, current.period, current.startedAt);
    }
    return _payments.reversed.toList();
  }

  void _addPayment(String orderId, PlanModel plan, BillingPeriod period, DateTime at) => _payments.add(
        PaymentModel(
          orderId: orderId,
          plan: plan.code,
          period: period,
          amount: period == BillingPeriod.yearly ? plan.yearlyPrice : plan.monthlyPrice,
          status: PaymentStatus.completed,
          method: PaymentMethod.bankCard,
          createdAt: at,
          paidAt: at,
        ),
      );

  @override
  Future<PaymentOrderModel> createOrder(PaymentRequest request) async {
    await fetchPayments();
    final now = DateTime.now();
    final orderId = '${now.millisecondsSinceEpoch}';
    final subscription = await _activate(request.plan, request.period, from: now);
    _addPayment(orderId, subscription.plan, request.period, now);
    return PaymentOrderModel(
      orderId: orderId,
      amount: _payments.last.amount,
      actionUrl: '${ApiConfig.baseUrl}/my-account?payment=success',
      fields: const {},
    );
  }

  /// Pulsuz günlərdə ödənilən paket onların sonundan başlayır (serverdəki kimi).
  @override
  Future<PlanTerms> fetchTerms() async {
    final current = await fetchCurrent();
    if (current == null || !current.trial) return const PlanTerms();
    return PlanTerms(free: {
      for (final period in BillingPeriod.values)
        period: KeptDays(how: KeptHow.free, end: current.expiresAt.add(period.length)),
    });
  }

  @override
  Future<void> sendPricingEvent(PriceSeen event) async {}
}
