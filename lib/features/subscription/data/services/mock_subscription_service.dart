import 'dart:convert';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/storage/local_storage.dart';
import '../models/subscription_models.dart';
import 'subscription_service.dart';

/// Mock: kart nömrəsi `0000` ilə bitirsə ödəniş rədd edilir.
class MockSubscriptionService implements SubscriptionService {
  const MockSubscriptionService(this._storage);

  final LocalStorage _storage;

  static const plans = [
    PlanModel(
      code: 'starter',
      monthlyPrice: 99,
      yearlyPrice: 999,
      yearlyListPrice: 1188,
      categoryLimit: 1,
      features: [
        {'type': 'emailAddresses', 'value': 1},
        {'type': 'dailyCheck'},
        {'type': 'categories', 'value': 1, 'highlighted': true},
        {'type': 'directLinks'},
      ],
    ),
    PlanModel(
      code: 'pro',
      monthlyPrice: 149,
      yearlyPrice: 1499,
      yearlyListPrice: 1788,
      categoryLimit: 3,
      popular: true,
      features: [
        {'type': 'fastCheck', 'value': 15, 'highlighted': true},
        {'type': 'unlimitedEmails'},
        {'type': 'categories', 'value': 3, 'highlighted': true},
        {'type': 'export'},
        {'type': 'archive'},
      ],
    ),
    PlanModel(
      code: 'enterprise',
      monthlyPrice: 299,
      yearlyPrice: 2999,
      yearlyListPrice: 3588,
      whatsapp: true,
      features: [
        {'type': 'teamEmails', 'value': 5},
        {'type': 'whatsapp', 'highlighted': true},
        {'type': 'unlimitedCategories', 'highlighted': true},
        {'type': 'manager'},
      ],
    ),
  ];

  @override
  Future<List<PlanModel>> fetchPlans() async {
    await Future<void>.delayed(AppConstants.mockLatency * .6);
    return plans;
  }

  @override
  Future<SubscriptionModel?> fetchCurrent() async {
    await Future<void>.delayed(AppConstants.mockLatency * .5);
    final raw = _storage.getString(StorageKeys.mockSubscription);
    if (raw != null) return SubscriptionModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    if (_storage.getBool(StorageKeys.mockSeeded) ?? false) return null;

    // Demo hesab: 12 gün əvvəl alınmış Peşəkar paket.
    final now = DateTime.now();
    final seeded = SubscriptionModel(
      plan: plans[1],
      period: 'monthly',
      startedAt: now.subtract(const Duration(days: 12)),
      expiresAt: now.add(const Duration(days: 18)),
    );
    await _storage.setString(StorageKeys.mockSubscription, jsonEncode(seeded.toJson()));
    await _storage.setBool(StorageKeys.mockSeeded, value: true);
    return seeded;
  }

  @override
  Future<SubscriptionModel> payByCard(Map<String, dynamic> body) async {
    await Future<void>.delayed(AppConstants.mockLatency * 2.5);
    final number = (body['card_number'] as String).replaceAll(' ', '');
    if (number.endsWith('0000')) throw const AppException(FailureCode.paymentDeclined);
    final plan = plans.firstWhere((p) => p.code == body['plan']);
    final now = DateTime.now();
    final yearly = body['period'] == 'yearly';
    final sub = SubscriptionModel(
      plan: plan,
      period: yearly ? 'yearly' : 'monthly',
      startedAt: now,
      expiresAt: now.add(Duration(days: yearly ? 365 : 30)),
    );
    await _storage.setString(StorageKeys.mockSubscription, jsonEncode(sub.toJson()));
    await _storage.setBool(StorageKeys.mockSeeded, value: true);
    return sub;
  }

  @override
  Future<void> requestInvoice(Map<String, dynamic> body) async {
    await Future<void>.delayed(AppConstants.mockLatency * 1.5);
  }
}
