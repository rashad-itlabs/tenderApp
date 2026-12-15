import '../../../../core/result/result.dart';
import '../entities/payment.dart';
import '../entities/subscription.dart';
import '../entities/subscription_plan.dart';

abstract interface class SubscriptionRepository {
  /// Abunəlik dəyişəndə (ödənişdən sonra) siqnal verir.
  Stream<void> get changes;

  Future<Result<List<SubscriptionPlan>>> getPlans();

  /// Aktiv abunəlik yoxdursa `null`.
  Future<Result<Subscription?>> getCurrent();

  /// Son ödənişlər, yenidən köhnəyə.
  Future<Result<List<Payment>>> getPayments();

  Future<Result<PaymentOrder>> createOrder(PaymentRequest request);

  /// Sifarişin serverdəki vəziyyəti. Bankın səhifəsi "uğurlu" desə belə, paketi
  /// yalnız server aktivləşdirir. Tamamlanıbsa, [changes] siqnal verir.
  Future<Result<PaymentStatus>> checkOrder(String orderId);
}
