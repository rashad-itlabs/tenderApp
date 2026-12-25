import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/features/subscription/domain/entities/plan_terms.dart';
import 'package:tender/features/subscription/domain/entities/price_seen.dart';
import 'package:tender/features/subscription/domain/entities/subscription.dart';
import 'package:tender/features/subscription/domain/entities/subscription_plan.dart';
import 'package:tender/features/subscription/presentation/bloc/pricing/pricing_bloc.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeSubscriptionRepository subscriptions;

  setUp(() => subscriptions = FakeSubscriptionRepository()..plans = FakeSubscriptionRepository.all);

  Subscription running(PlanCode code, {bool trial = false}) {
    final now = DateTime.now();
    return Subscription(
      plan: FakeSubscriptionRepository.all.firstWhere((p) => p.code == code),
      period: BillingPeriod.monthly,
      startedAt: now.subtract(const Duration(days: 2)),
      expiresAt: now.add(const Duration(days: 5)),
      isTrial: trial,
    );
  }

  PricingBloc build() => PricingBloc(subscriptions, seenAfter: const Duration(milliseconds: 10));

  Future<PricingState> loaded(PricingBloc b) async {
    b.add(const PricingStarted());
    return b.stream.firstWhere((s) => s.status == LoadStatus.success);
  }

  test('pulsuz günlərdə üç paket də alına bilər, Pro seçilib', () async {
    subscriptions.current = running(PlanCode.enterprise, trial: true);
    final b = build();
    final state = await loaded(b);
    for (final code in PlanCode.values) {
      expect(state.isCurrent(code), isFalse, reason: code.name);
    }
    expect(state.selected, PlanCode.pro);
    expect(state.isTrial, isTrue);
    await b.close();
  });

  test('ödənilmiş paket cari sayılır və seçilir: onu uzatmaq olar', () async {
    subscriptions.current = running(PlanCode.pro);
    final b = build();
    final state = await loaded(b);
    expect(state.isCurrent(PlanCode.pro), isTrue);
    expect(state.selected, PlanCode.pro);
    expect(state.isTrial, isFalse);
    // Başqa dövr cari deyil: illik Pro adi qaydada alınır.
    b.add(const PricingPeriodChanged(BillingPeriod.yearly));
    expect((await b.stream.first).isCurrent(PlanCode.pro), isFalse);
    await b.close();
  });

  test('paketsiz hesaba Pro təklif olunur', () async {
    final b = build();
    expect((await loaded(b)).selected, PlanCode.pro);
    await b.close();
  });

  test('"pulsuz günləriniz itmir" yalnız days_kept olanda', () async {
    subscriptions
      ..current = running(PlanCode.enterprise, trial: true)
      ..terms = Ok(PlanTerms(free: {
        BillingPeriod.monthly: KeptDays(how: KeptHow.free, end: DateTime(2027, 1, 26, 14)),
      }));
    final b = build();
    expect((await loaded(b)).trialKept, isTrue);
    await b.close();

    subscriptions.terms = const Ok(PlanTerms());
    final b2 = build();
    expect((await loaded(b2)).trialKept, isFalse);
    await b2.close();
  });

  test('paketlər bir müddət göründükdən sonra pricing_view bir dəfə gedir', () async {
    final b = build();
    await loaded(b);
    expect(subscriptions.seen, isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    // Yenidən yükləmə ikinci hadisə göndərmir.
    b.add(const PricingStarted());
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(subscriptions.seen, [const PriceSeen.plans()]);
    await b.close();
  });

  test('ekran tez bağlanıbsa, pricing_view getmir', () async {
    final b = build();
    await loaded(b);
    await b.close();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(subscriptions.seen, isEmpty);
  });

  test('ekran paketlər gəlməmiş bağlanıbsa, pricing_view getmir', () async {
    final gate = subscriptions.plansGate = Completer<void>();
    final b = build();
    b.add(const PricingStarted());
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final closing = b.close();
    await Future<void>.delayed(const Duration(milliseconds: 5));
    gate.complete();
    await closing;
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(subscriptions.seen, isEmpty);
  });

  blocTest<PricingBloc, PricingState>(
    'komanda üzvü paketləri görmür və pricing_view getmir',
    setUp: () => subscriptions.terms = const Ok(PlanTerms(teamMember: true)),
    build: build,
    act: (b) => b.add(const PricingStarted()),
    wait: const Duration(milliseconds: 30),
    verify: (b) {
      expect(b.state.terms.teamMember, isTrue);
      expect(subscriptions.seen, isEmpty);
    },
  );
}
