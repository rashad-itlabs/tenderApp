import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/features/subscription/domain/entities/payment.dart';
import 'package:tender/features/subscription/domain/entities/plan_terms.dart';
import 'package:tender/features/subscription/domain/entities/price_seen.dart';
import 'package:tender/features/subscription/domain/entities/subscription_plan.dart';
import 'package:tender/features/subscription/presentation/bloc/payment/payment_bloc.dart';
import 'package:tender/features/subscription/presentation/checkout_form.dart';
import 'package:tender/features/subscription/presentation/pages/checkout_page.dart';
import 'package:tender/features/subscription/presentation/payment_args.dart';
import 'package:tender/features/tenders/domain/entities/tender_category.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeSubscriptionRepository subscriptions;
  late FakeCategoryRepository categories;

  setUp(() {
    subscriptions = FakeSubscriptionRepository();
    categories = FakeCategoryRepository(watched: {CategoryCode.it});
  });

  PaymentBloc build() => PaymentBloc(
        subscriptions,
        categories,
        const PaymentArgs(plan: PlanCode.pro, period: BillingPeriod.monthly),
        checkInterval: Duration.zero,
      );

  Future<void> checkout(PaymentBloc b, CheckoutResult result) async {
    b.add(const PaymentStarted());
    await b.stream.firstWhere((s) => s.status == LoadStatus.success);
    b.add(const PaymentSubmitted());
    await b.stream.firstWhere((s) => s.order != null);
    b.add(PaymentCheckoutClosed(result));
    await b.stream.firstWhere((s) => !s.submitStatus.isSubmitting);
  }

  test('ödəniş addımı açılanda pay_open gedir', () async {
    final b = build();
    expect(subscriptions.seen, [const PriceSeen.payment(PlanCode.pro, BillingPeriod.monthly)]);
    await b.close();
  });

  test('bitmə tarixi serverin days_kept-indən, yoxdursa bugündən 30 gün', () async {
    final end = DateTime(2027, 1, 26, 14);
    subscriptions.terms = Ok(PlanTerms(free: {BillingPeriod.monthly: KeptDays(how: KeptHow.free, end: end)}));
    final b = build()..add(const PaymentStarted());
    final state = await b.stream.firstWhere((s) => s.status == LoadStatus.success);
    expect(state.kept?.how, KeptHow.free);
    expect(state.endsAt(DateTime(2026, 12, 24)), end);
    await b.close();

    subscriptions.terms = const Ok(PlanTerms());
    final b2 = build()..add(const PaymentStarted());
    final plain = await b2.stream.firstWhere((s) => s.status == LoadStatus.success);
    expect(plain.kept, isNull);
    expect(plain.endsAt(DateTime(2026, 12, 24)), DateTime(2026, 12, 24).add(const Duration(days: 30)));
    await b2.close();
  });

  test('işləyən paketin günləri (days_kept_paid) pulsuz günlərdən öndə gəlir', () async {
    final paid = KeptDays(how: KeptHow.money, end: DateTime(2027, 2, 20, 14), from: PlanCode.starter, left: 15, days: 10);
    subscriptions.terms = Ok(PlanTerms(
      free: {BillingPeriod.monthly: KeptDays(how: KeptHow.free, end: DateTime(2027, 1, 26, 14))},
      paid: {PlanCode.pro: {BillingPeriod.monthly: paid}},
    ));
    final b = build()..add(const PaymentStarted());
    final state = await b.stream.firstWhere((s) => s.status == LoadStatus.success);
    expect(state.kept, paid);
    await b.close();
  });

  test('öz paketini uzadanda bitmə tarixi days_kept_paid-dən (same): qalan günlər itmir', () async {
    final end = DateTime(2027, 2, 20, 14);
    subscriptions
      ..current = FakeSubscriptionRepository.proSubscription()
      ..terms = Ok(PlanTerms(paid: {
        PlanCode.pro: {BillingPeriod.monthly: KeptDays(how: KeptHow.same, end: end)},
      }));
    final b = build()..add(const PaymentStarted());
    final state = await b.stream.firstWhere((s) => s.status == LoadStatus.success);
    expect(state.kept?.how, KeptHow.same);
    expect(state.endsAt(DateTime(2026, 12, 24)), end);
    await b.close();
  });

  test('şərtlər oxunmasa da ödəniş addımı açılır', () async {
    subscriptions.terms = const Err(Failure(FailureCode.network));
    final b = build()..add(const PaymentStarted());
    final state = await b.stream.firstWhere((s) => s.status != LoadStatus.loading);
    expect(state.status, LoadStatus.success);
    expect(state.kept, isNull);
    await b.close();
  });

  blocTest<PaymentBloc, PaymentState>(
    'bank "uğurlu" desə də, paket serverin təsdiqindən sonra aktiv sayılır',
    setUp: () => subscriptions.orderChecks = [
      const Ok(PaymentStatus.pending),
      const Err(Failure(FailureCode.network)),
      const Ok(PaymentStatus.completed),
    ],
    build: build,
    act: (b) => checkout(b, CheckoutResult.success),
    verify: (b) {
      expect(subscriptions.checks, 3);
      expect(b.state.outcome, PaymentOutcome.paid);
    },
  );

  blocTest<PaymentBloc, PaymentState>(
    'server hələ təsdiqləməyibsə, ödəniş gözləmədə qalır',
    setUp: () => subscriptions.orderChecks = [const Ok(PaymentStatus.pending)],
    build: build,
    act: (b) => checkout(b, CheckoutResult.success),
    verify: (b) => expect(b.state.outcome, PaymentOutcome.pending),
  );

  blocTest<PaymentBloc, PaymentState>(
    'rədd edilmiş ödəniş xəta kimi göstərilir',
    setUp: () => subscriptions.orderChecks = [const Ok(PaymentStatus.failed)],
    build: build,
    act: (b) => checkout(b, CheckoutResult.failed),
    verify: (b) {
      expect(b.state.outcome, isNull);
      expect(b.state.actionFailure?.value.code, FailureCode.paymentDeclined);
    },
  );

  blocTest<PaymentBloc, PaymentState>(
    'bankın səhifəsi bağlanıbsa, yenidən cəhd etmək olar',
    setUp: () => subscriptions.orderChecks = [const Ok(PaymentStatus.pending)],
    build: build,
    act: (b) => checkout(b, CheckoutResult.dismissed),
    verify: (b) {
      expect(b.state.outcome, isNull);
      expect(b.state.submitStatus, FormStatus.initial);
    },
  );

  blocTest<PaymentBloc, PaymentState>(
    'kateqoriya seçilməyibsə, sifariş yaradılmır',
    setUp: () => categories.watched = {},
    build: build,
    act: (b) async {
      b.add(const PaymentStarted());
      await b.stream.firstWhere((s) => s.status == LoadStatus.success);
      b.add(const PaymentSubmitted());
    },
    verify: (b) {
      expect(b.state.needsCategories, isTrue);
      expect(subscriptions.orders, isEmpty);
    },
  );

  test('bankın formasında dəyərlər HTML-dən qorunur', () {
    final html = CheckoutForm.html(const PaymentOrder(
      orderId: '1',
      amount: 149,
      actionUrl: 'https://bank.example/pay?a=1&b=2',
      fields: {'hash': '"><script>alert(1)</script>'},
    ));
    expect(html, contains('action="https://bank.example/pay?a=1&amp;b=2"'));
    expect(html, isNot(contains('<script>alert')));
  });

  test('nəticə yalnız tender.az-ın qayıdış ünvanından oxunur', () {
    expect(CheckoutPage.resultOf('https://tender.az/my-account?payment=success&plan=Pro'), CheckoutResult.success);
    expect(CheckoutPage.resultOf('https://tender.az/my-account?payment=failed'), CheckoutResult.failed);
    expect(CheckoutPage.resultOf('https://tender.az/my-account'), isNull);
    expect(CheckoutPage.resultOf('https://tender.az.evil.example/my-account?payment=success'), isNull);
    expect(CheckoutPage.resultOf('https://bank.example/my-account?payment=success'), isNull);
  });
}
