import 'dart:async';

import '../../../../core/result/result.dart';
import '../../domain/entities/payment.dart';
import '../../domain/entities/plan_terms.dart';
import '../../domain/entities/price_seen.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../services/subscription_service.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  SubscriptionRepositoryImpl(this._service);

  final SubscriptionService _service;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<Result<List<SubscriptionPlan>>> getPlans() =>
      guard(() async => (await _service.fetchPlans()).map((m) => m.toEntity()).toList());

  @override
  Future<Result<Subscription?>> getCurrent() => guard(() async {
        final sub = (await _service.fetchCurrent())?.toEntity();
        if (sub == null || !sub.isActiveAt(DateTime.now())) return null;
        return sub;
      });

  @override
  Future<Result<List<Payment>>> getPayments() =>
      guard(() async => (await _service.fetchPayments()).map((m) => m.toEntity()).toList());

  @override
  Future<Result<PaymentOrder>> createOrder(PaymentRequest request) =>
      guard(() async => (await _service.createOrder(request)).toEntity());

  @override
  Future<Result<PaymentStatus>> checkOrder(String orderId) => guard(() async {
        final payments = await _service.fetchPayments();
        final status = payments.where((p) => p.orderId == orderId).firstOrNull?.status ?? PaymentStatus.pending;
        if (status == PaymentStatus.completed) _changes.add(null);
        return status;
      });

  @override
  Future<Result<PlanTerms>> getTerms() => guard(_service.fetchTerms);

  @override
  void track(PriceSeen event) {
    // Təkrar göndərilmir, xəta istifadəçiyə çıxmır.
    _service.sendPricingEvent(event).ignore();
  }
}
