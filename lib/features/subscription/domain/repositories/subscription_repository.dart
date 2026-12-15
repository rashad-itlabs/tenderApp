import '../../../../core/result/result.dart';
import '../entities/subscription.dart';
import '../entities/subscription_plan.dart';

abstract interface class SubscriptionRepository {
  /// Abunəlik dəyişəndə (ödənişdən sonra) siqnal verir.
  Stream<void> get changes;

  Future<Result<List<SubscriptionPlan>>> getPlans();

  /// Aktiv abunəlik yoxdursa `null`.
  Future<Result<Subscription?>> getCurrent();

  Future<Result<Subscription>> pay(PaymentRequest request);

  Future<Result<void>> requestInvoice(PaymentRequest request);
}
