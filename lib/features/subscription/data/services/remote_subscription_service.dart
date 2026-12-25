import '../../../../core/network/api_client.dart';
import '../../../account/data/account_api.dart';
import '../../domain/entities/payment.dart';
import '../../domain/entities/plan_terms.dart';
import '../../domain/entities/price_seen.dart';
import '../models/payment_models.dart';
import '../models/subscription_models.dart';
import 'subscription_service.dart';

class RemoteSubscriptionService implements SubscriptionService {
  const RemoteSubscriptionService(this._api, this._account);

  final ApiClient _api;
  final AccountApi _account;

  @override
  Future<List<PlanModel>> fetchPlans() async => (await _account.fetch()).plans;

  @override
  Future<SubscriptionModel?> fetchCurrent() async => (await _account.fetch()).subscription;

  @override
  Future<List<PaymentModel>> fetchPayments() async => (await _account.fetch()).payments;

  @override
  Future<PaymentOrderModel> createOrder(PaymentRequest request) async {
    final json = await _api.post('/api/user/subscribe', body: {
      'plan_name': request.plan.name,
      'billing_cycle': request.period.name,
      'payment_method': request.method.apiCode,
    });
    return PaymentOrderModel.fromJson(json);
  }

  @override
  Future<PlanTerms> fetchTerms() async => (await _account.fetch()).terms;

  /// Server boş 204 qaytarır; nəticəni heç kim gözləmir.
  @override
  Future<void> sendPricingEvent(PriceSeen event) => _api.post('/api/pricing-event', body: {
        'event': event.event,
        'place': 'app',
        if (event.plan case final plan?) 'plan': plan.name,
        if (event.period case final period?) 'cycle': period.name,
      });
}
