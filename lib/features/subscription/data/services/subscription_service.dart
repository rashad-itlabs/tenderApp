import '../models/subscription_models.dart';

abstract interface class SubscriptionService {
  /// `GET /plans`
  Future<List<PlanModel>> fetchPlans();

  /// `GET /me/subscription` — yoxdursa `null`.
  Future<SubscriptionModel?> fetchCurrent();

  /// `POST /payments/card`
  Future<SubscriptionModel> payByCard(Map<String, dynamic> body);

  /// `POST /payments/invoice`
  Future<void> requestInvoice(Map<String, dynamic> body);
}
