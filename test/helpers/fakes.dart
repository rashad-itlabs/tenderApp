import 'dart:async';

import 'package:tender/core/result/result.dart';
import 'package:tender/core/utils/formatters.dart';
import 'package:tender/features/auth/domain/entities/user.dart';
import 'package:tender/features/auth/domain/repositories/auth_repository.dart';
import 'package:tender/features/categories/domain/entities/watched_categories.dart';
import 'package:tender/features/categories/domain/repositories/category_repository.dart';
import 'package:tender/features/subscription/domain/entities/payment.dart';
import 'package:tender/features/subscription/domain/entities/plan_terms.dart';
import 'package:tender/features/subscription/domain/entities/price_seen.dart';
import 'package:tender/features/subscription/domain/entities/subscription.dart';
import 'package:tender/features/subscription/domain/entities/subscription_plan.dart';
import 'package:tender/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:tender/features/tenders/domain/entities/tender_category.dart';
import 'package:tender/features/profile/domain/entities/account_deletion.dart';
import 'package:tender/features/profile/domain/entities/contact_code.dart';
import 'package:tender/features/profile/domain/repositories/profile_repository.dart';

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

  Result<LoginOutcome> loginResult = const Ok(LoggedIn(testUser));
  Result<LoginOutcome?> completeResult = const Ok(LoggedIn(testUser));
  bool emailVerified = true;
  Result<CompanyInfo> voenResult = const Ok(CompanyInfo(voen: '1402715001', name: '“Bakı İnşaat Qrupu” MMC'));
  final lookups = <String>[];

  @override
  Stream<User?> get userChanges => _users.stream;

  @override
  User? currentUser;

  @override
  Future<Result<User?>> restoreSession() async => const Ok(null);

  @override
  Future<Result<LoginOutcome>> login({required String email, required String password, required bool remember}) async =>
      loginResult;

  @override
  Future<Result<CompanyInfo>> lookupVoen(String voen) async {
    lookups.add(voen);
    return voenResult;
  }

  @override
  Future<Result<RegistrationTicket>> register(RegisterParams params) async =>
      Ok(RegistrationTicket(email: params.email, maskedPhone: Formatters.maskPhone(params.phone)));

  @override
  Future<Result<void>> verifySms(String email, String code) async => const Ok(null);

  @override
  Future<Result<void>> resendSms(String email) async => const Ok(null);

  @override
  Future<Result<void>> resendEmail(String email) async => const Ok(null);

  @override
  Future<Result<bool>> checkEmailVerified(String email) async => Ok(emailVerified);

  @override
  Future<Result<LoginOutcome?>> completeRegistration(String email) async => completeResult;

  @override
  Future<void> updateUser(User user) async => _users.add(currentUser = user);

  @override
  Future<Result<void>> logout() async => const Ok(null);

  Result<String?> restoreResult = const Ok('Hesabınız bərpa olundu.');
  int forgotten = 0;

  @override
  Future<Result<String?>> restoreAccount() async => restoreResult;

  @override
  Future<void> forgetAccount() async {
    forgotten++;
    _users.add(currentUser = null);
  }
}

class FakeCategoryRepository implements CategoryRepository {
  FakeCategoryRepository({this.watched = const {}, this.limit = 3});

  Set<CategoryCode> watched;
  int? limit;
  Set<CategoryCode>? saved;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<Result<List<TenderCategory>>> getCategories() async => Ok([
        for (final c in CategoryCode.values) TenderCategory(code: c, tenderCount: 10),
      ]);

  @override
  Future<Result<WatchedCategories>> getWatched() async => Ok(WatchedCategories(codes: watched, limit: limit));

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

  /// Paket ekranının testləri üçün üç paket.
  static const all = [
    SubscriptionPlan(code: PlanCode.starter, monthlyPrice: 99, yearlyPrice: 999, yearlyListPrice: 1188, features: [], categoryLimit: 1),
    pro,
    SubscriptionPlan(code: PlanCode.enterprise, monthlyPrice: 299, yearlyPrice: 2999, yearlyListPrice: 3588, features: []),
  ];

  List<SubscriptionPlan> plans = const [pro];

  /// Verilibsə, paketlərin cavabı bu tamamlanana qədər gəlmir.
  Completer<void>? plansGate;

  @override
  Future<Result<List<SubscriptionPlan>>> getPlans() async {
    await plansGate?.future;
    return Ok(plans);
  }

  @override
  Future<Result<Subscription?>> getCurrent() async => Ok(current);

  /// Ardıcıl yoxlamaların cavabları; sonuncusu təkrarlanır.
  List<Result<PaymentStatus>> orderChecks = [const Ok(PaymentStatus.completed)];
  final orders = <PaymentRequest>[];
  int checks = 0;

  @override
  Future<Result<List<Payment>>> getPayments() async => const Ok([]);

  @override
  Future<Result<PaymentOrder>> createOrder(PaymentRequest request) async {
    orders.add(request);
    return const Ok(PaymentOrder(orderId: 'ord-1', amount: 149, actionUrl: 'https://bank.example/pay', fields: {}));
  }

  @override
  Future<Result<PaymentStatus>> checkOrder(String orderId) async =>
      orderChecks[checks++ < orderChecks.length ? checks - 1 : orderChecks.length - 1];

  Result<PlanTerms> terms = const Ok(PlanTerms());

  /// Serverə gedən `pricing-event`-lər.
  final seen = <PriceSeen>[];

  @override
  Future<Result<PlanTerms>> getTerms() async => terms;

  @override
  void track(PriceSeen event) => seen.add(event);
}

class FakeProfileRepository implements ProfileRepository {
  Result<void> updateResult = const Ok(null);
  final codeResults = <ContactChannel, Result<ContactCode>>{
    ContactChannel.phone: const Ok(ContactCode(
      channel: ContactChannel.phone,
      to: '+994 (55) 111-22-33',
      validFor: Duration(minutes: 5),
      resendAfter: Duration(minutes: 1),
    )),
    ContactChannel.email: const Ok(ContactCode(
      channel: ContactChannel.email,
      to: 'yeni@sirket.az',
      validFor: Duration(minutes: 15),
      resendAfter: Duration(minutes: 1),
    )),
  };
  Result<void> confirmResult = const Ok(null);

  /// Kod istənilən nömrə və ünvanlar, yazılan kodlar və yadda saxlanılan adlar.
  final asked = <(ContactChannel, String)>[];
  final codes = <(ContactChannel, String)>[];
  final saved = <String>[];

  @override
  Future<Result<void>> update({required String fullName, required String companyName}) async {
    saved.add(fullName);
    return updateResult;
  }

  @override
  Future<Result<ContactCode>> requestCode(ContactChannel channel, String to) async {
    asked.add((channel, to));
    return codeResults[channel]!;
  }

  @override
  Future<Result<void>> confirmCode(ContactChannel channel, String code) async {
    codes.add((channel, code));
    return confirmResult;
  }

  @override
  Future<Result<void>> sendTestEmail() async => const Ok(null);

  /// Birinci ekranın ardıcıl cavabları; sonuncusu təkrarlanır.
  List<Result<AccountDeletion>> deletions = [const Ok(AccountDeletion(erase: ['Profil'], keep: ['Ödənişlər']))];
  Result<DeletionAnswer> deleteResult = const Ok(PasswordRefused('Şifrə yanlışdır.'));
  final passwords = <String>[];
  int deletionLoads = 0;

  @override
  Future<Result<bool>> canDeleteAccount() async => const Ok(true);

  @override
  Future<Result<AccountDeletion>> getDeletion() async =>
      deletions[deletionLoads++ < deletions.length ? deletionLoads - 1 : deletions.length - 1];

  @override
  Future<Result<DeletionAnswer>> deleteAccount(String password) async {
    passwords.add(password);
    return deleteResult;
  }
}
