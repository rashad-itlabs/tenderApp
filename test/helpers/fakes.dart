import 'dart:async';

import 'package:tender/core/result/result.dart';
import 'package:tender/features/auth/domain/entities/user.dart';
import 'package:tender/features/auth/domain/repositories/auth_repository.dart';
import 'package:tender/features/categories/domain/repositories/category_repository.dart';
import 'package:tender/features/subscription/domain/entities/subscription.dart';
import 'package:tender/features/subscription/domain/entities/subscription_plan.dart';
import 'package:tender/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:tender/features/tenders/domain/entities/tender_category.dart';

const testUser = User(
  id: 'u1',
  fullName: 'Rashad Aliyev',
  email: 'eli@sirket.az',
  phone: '+994501234567',
  voen: '1402715001',
  companyName: 'Test MMC',
);

class FakeAuthRepository implements AuthRepository {
  final _users = StreamController<User?>.broadcast();

  Result<User> loginResult = const Ok(testUser);
  Result<CompanyInfo> voenResult = const Ok(CompanyInfo(voen: '1402715001', name: '“Bakı İnşaat Qrupu” MMC'));
  final lookups = <String>[];

  @override
  Stream<User?> get userChanges => _users.stream;

  @override
  User? currentUser;

  @override
  Future<Result<User?>> restoreSession() async => const Ok(null);

  @override
  Future<Result<User>> login({required String email, required String password, required bool remember}) async =>
      loginResult;

  @override
  Future<Result<CompanyInfo>> lookupVoen(String voen) async {
    lookups.add(voen);
    return voenResult;
  }

  @override
  Future<Result<RegistrationTicket>> register(RegisterParams params) async =>
      Ok(RegistrationTicket(id: 't1', email: params.email, phone: params.phone));

  @override
  Future<Result<void>> verifySms(String ticketId, String code) async => const Ok(null);

  @override
  Future<Result<void>> resendSms(String ticketId) async => const Ok(null);

  @override
  Future<Result<void>> resendEmail(String ticketId) async => const Ok(null);

  @override
  Future<Result<bool>> checkEmailVerified(String ticketId) async => const Ok(true);

  @override
  Future<Result<User>> completeRegistration(String ticketId) async => const Ok(testUser);

  @override
  Future<Result<void>> logout() async => const Ok(null);
}

class FakeCategoryRepository implements CategoryRepository {
  FakeCategoryRepository({this.watched = const {}});

  Set<CategoryCode> watched;
  Set<CategoryCode>? saved;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<Result<List<TenderCategory>>> getCategories() async => Ok([
        for (final c in CategoryCode.values) TenderCategory(code: c, activeCount: 10),
      ]);

  @override
  Future<Result<Set<CategoryCode>>> getWatched() async => Ok(watched);

  @override
  Future<Result<void>> saveWatched(Set<CategoryCode> codes) async {
    saved = codes;
    return const Ok(null);
  }
}

class FakeSubscriptionRepository implements SubscriptionRepository {
  FakeSubscriptionRepository({this.current});

  Subscription? current;

  static const pro = SubscriptionPlan(
    code: PlanCode.pro,
    monthlyPrice: 149,
    yearlyPrice: 1499,
    yearlyListPrice: 1788,
    features: [],
    categoryLimit: 3,
  );

  static Subscription proSubscription() {
    final now = DateTime.now();
    return Subscription(
      plan: pro,
      period: BillingPeriod.monthly,
      startedAt: now.subtract(const Duration(days: 12)),
      expiresAt: now.add(const Duration(days: 18)),
    );
  }

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<Result<List<SubscriptionPlan>>> getPlans() async => const Ok([pro]);

  @override
  Future<Result<Subscription?>> getCurrent() async => Ok(current);

  @override
  Future<Result<Subscription>> pay(PaymentRequest request) async => Ok(proSubscription());

  @override
  Future<Result<void>> requestInvoice(PaymentRequest request) async => const Ok(null);
}
