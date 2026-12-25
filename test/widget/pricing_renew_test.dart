import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tender/app/di/injection.dart';
import 'package:tender/app/router/app_routes.dart';
import 'package:tender/core/l10n/generated/app_localizations.dart';
import 'package:tender/core/theme/app_theme.dart';
import 'package:tender/features/subscription/domain/entities/subscription.dart';
import 'package:tender/features/subscription/domain/entities/subscription_plan.dart';
import 'package:tender/features/subscription/presentation/bloc/pricing/pricing_bloc.dart';
import 'package:tender/features/subscription/presentation/pages/pricing_page.dart';
import 'package:tender/features/subscription/presentation/payment_args.dart';
import 'package:tender/features/subscription/presentation/widgets/plan_card.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeSubscriptionRepository subscriptions;
  PaymentArgs? opened;

  setUp(() async {
    await sl.reset();
    opened = null;
    subscriptions = FakeSubscriptionRepository()..plans = FakeSubscriptionRepository.all;
    sl.registerFactory<PricingBloc>(() => PricingBloc(subscriptions, seenAfter: Duration.zero));
  });

  tearDown(sl.reset);

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        locale: const Locale('az'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(routes: [
          GoRoute(path: '/', builder: (_, _) => const PricingPage()),
          GoRoute(
            path: AppRoutes.payment,
            builder: (_, s) {
              opened = s.extra as PaymentArgs?;
              return const Text('ödəniş');
            },
          ),
        ]),
      ),
    );
    await tester.pumpAndSettle();
  }

  PlanCard card(WidgetTester tester, PlanCode code) =>
      tester.widget<PlanCard>(find.byWidgetPredicate((w) => w is PlanCard && w.plan.code == code));

  testWidgets('ödənilmiş Pro: Pro seçilib, "Paketinizi uzadın" eyni paket və dövrlə ödənişə aparır', (tester) async {
    subscriptions.current = FakeSubscriptionRepository.proSubscription();
    await pump(tester);

    expect(card(tester, PlanCode.pro).selected, isTrue);
    expect(card(tester, PlanCode.pro).isCurrent, isTrue);
    expect(find.text('Cari paket'), findsOneWidget);

    final renew = find.text('Paketinizi uzadın');
    await tester.ensureVisible(renew);
    await tester.pumpAndSettle();
    await tester.tap(renew);
    await tester.pumpAndSettle();
    expect(find.text('ödəniş'), findsOneWidget);
    expect(opened, const PaymentArgs(plan: PlanCode.pro, period: BillingPeriod.monthly));
  });

  testWidgets('başqa dövr adi qaydada alınır: illik Pro-da "uzat" yoxdur', (tester) async {
    subscriptions.current = FakeSubscriptionRepository.proSubscription();
    await pump(tester);

    await tester.tap(find.text('İllik Ödəniş'));
    await tester.pumpAndSettle();
    expect(find.text('Paketinizi uzadın'), findsNothing);
    expect(find.text('Cari paket'), findsNothing);

    final buy = find.text('1 illik paketi seç');
    await tester.ensureVisible(buy);
    await tester.pumpAndSettle();
    await tester.tap(buy);
    await tester.pumpAndSettle();
    expect(opened, const PaymentArgs(plan: PlanCode.pro, period: BillingPeriod.yearly));
  });

  testWidgets('pulsuz günlərdə "öz" paket yoxdur: "uzat" düyməsi görünmür', (tester) async {
    final paid = FakeSubscriptionRepository.proSubscription();
    subscriptions.current = Subscription(
      plan: paid.plan,
      period: paid.period,
      startedAt: paid.startedAt,
      expiresAt: paid.expiresAt,
      isTrial: true,
    );
    await pump(tester);

    expect(card(tester, PlanCode.pro).selected, isTrue);
    expect(card(tester, PlanCode.pro).isCurrent, isFalse);
    expect(find.text('Paketinizi uzadın'), findsNothing);
  });
}
