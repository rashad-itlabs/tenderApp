import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/features/subscription/domain/entities/payment.dart';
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
