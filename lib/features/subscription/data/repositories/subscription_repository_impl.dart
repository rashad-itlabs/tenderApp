import 'dart:async';

import '../../../../core/result/result.dart';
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
        final model = await _service.fetchCurrent();
        final sub = model?.toEntity();
        if (sub == null || !sub.isActiveAt(DateTime.now())) return null;
        return sub;
      });

  @override
  Future<Result<Subscription>> pay(PaymentRequest r) => guard(() async {
        final card = r.card!;
        final model = await _service.payByCard({
          'plan': r.plan.name,
          'period': r.period.name,
          'card_number': card.number,
          'card_expiry': card.expiry,
          'card_cvv': card.cvv,
        });
        _changes.add(null);
        return model.toEntity();
      });

  @override
  Future<Result<void>> requestInvoice(PaymentRequest r) =>
      guard(() => _service.requestInvoice({'plan': r.plan.name, 'period': r.period.name}));
}
