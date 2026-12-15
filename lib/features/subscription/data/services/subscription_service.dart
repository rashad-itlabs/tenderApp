import '../../domain/entities/payment.dart';
import '../models/payment_models.dart';
import '../models/subscription_models.dart';

abstract interface class SubscriptionService {
  /// `GET /api/mobile/account` → `plans`
  Future<List<PlanModel>> fetchPlans();

  /// `GET /api/mobile/account` → `subscription`; yoxdursa `null`.
  Future<SubscriptionModel?> fetchCurrent();

  /// `GET /api/mobile/account` → `payments`
  Future<List<PaymentModel>> fetchPayments();

  /// `POST /api/user/subscribe`
  Future<PaymentOrderModel> createOrder(PaymentRequest request);
}
