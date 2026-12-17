import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tender/app/app.dart';
import 'package:tender/app/di/injection.dart';
import 'package:tender/app/router/app_routes.dart';
import 'package:tender/core/network/token_store.dart';
import 'package:tender/core/storage/local_storage.dart';
import 'package:tender/core/widgets/floating_nav_bar.dart';
import 'package:tender/features/auth/data/models/user_model.dart';
import 'package:tender/features/auth/presentation/pages/login_page.dart';
import 'package:tender/features/home/presentation/pages/home_page.dart';
import 'package:tender/features/intel/data/services/intel_service.dart';
import 'package:tender/features/intel/data/services/mock_intel_service.dart';
import 'package:tender/features/intel/presentation/pages/analytics_page.dart';
import 'package:tender/features/intel/presentation/pages/buyers_page.dart';
import 'package:tender/features/intel/presentation/pages/competitor_page.dart';
import 'package:tender/features/intel/presentation/pages/competitors_page.dart';
import 'package:tender/features/intel/presentation/pages/past_tenders_page.dart';
import 'package:tender/features/notifications/presentation/pages/notifications_page.dart';
import 'package:tender/features/onboarding/presentation/pages/onboarding_page.dart';

/// "Kəşfiyyat" bağlı olan hesab.
class _NoIntelService extends MockIntelService {
  @override
  Future<bool> isAvailable() async => false;
}

Future<void> _boot(WidgetTester tester, Map<String, Object> prefs, {bool intel = true}) async {
  SharedPreferences.setMockInitialValues(prefs);
  FlutterSecureStorage.setMockInitialValues({if (prefs.containsKey(StorageKeys.user)) TokenStore.key: 'mock-token-1'});
  await sl.reset();
  await configureDependencies(useMocks: true);
  if (!intel) {
    await sl.unregister<IntelService>();
    sl.registerLazySingleton<IntelService>(_NoIntelService.new);
  }
  await tester.pumpWidget(const TenderApp());
  // Splash animasiyası + sessiyanın bərpası + ilk məlumatlar.
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

String _user({String fullName = 'Rashad Aliyev'}) => jsonEncode(
      UserModel(
        id: '1001',
        fullName: fullName,
        email: 'eli@sirket.az',
        phone: '+994501234567',
        voen: '1402715001',
        companyName: '“Bakı İnşaat Qrupu” MMC',
        isVerified: true,
      ).toJson(),
    );

/// Nişanlı düymənin adına oxunmamışların sayı da qoşulur.
Finder _nav(String label) =>
    find.descendant(of: find.byType(FloatingNavBar), matching: find.bySemanticsLabel(RegExp('^$label')));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('ilk açılışda onboarding göstərilir', (tester) async {
    await _boot(tester, {});
    expect(find.byType(OnboardingPage), findsOneWidget);
  });

  testWidgets('onboarding keçilibsə, giriş ekranı açılır', (tester) async {
    await _boot(tester, {StorageKeys.onboardingDone: true});
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('saxlanmış sessiya ilə birbaşa ana səhifə açılır', (tester) async {
    await _boot(tester, {StorageKeys.onboardingDone: true, StorageKeys.user: _user()});
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Rashad Aliyev'), findsOneWidget);
  });

  testWidgets('köhnə sessiyadakı ad "serverdən" yenilənir', (tester) async {
    await _boot(tester, {
      StorageKeys.onboardingDone: true,
      StorageKeys.user: _user(fullName: 'Əli Məmmədov'),
    });
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Rashad Aliyev'), findsOneWidget);
    expect(find.text('Əli Məmmədov'), findsNothing);
  });

  testWidgets('kabinetdən "Kəşfiyyat" bölmələri açılır', (tester) async {
    await _boot(tester, {StorageKeys.onboardingDone: true, StorageKeys.user: _user(), StorageKeys.locale: 'az'});
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    for (final (label, page) in [
      ('Keçmiş tenderlər', PastTendersPage),
      ('Rəqiblər', CompetitorsPage),
      ('Sifarişçilər', BuyersPage),
      ('Bazar analitikası', AnalyticsPage),
    ]) {
      GoRouter.of(tester.element(find.byType(Scaffold).last)).go(AppRoutes.profile);
      await settle();
      await tester.scrollUntilVisible(find.text(label), 200, scrollable: find.byType(Scrollable).last);
      await Scrollable.ensureVisible(tester.element(find.text(label)), alignment: .3);
      await settle();
      await tester.tap(find.text(label));
      await settle();
      expect(find.byType(page), findsOneWidget, reason: label);
      expect(tester.takeException(), isNull, reason: label);
    }
  });

  testWidgets('alt menyudan "Analitika" və onun qısa keçidləri açılır', (tester) async {
    await _boot(tester, {StorageKeys.onboardingDone: true, StorageKeys.user: _user(), StorageKeys.locale: 'az'});
    expect(_nav('Bildirişlər'), findsNothing);

    await _tap(tester, _nav('Analitika'));
    expect(find.byType(AnalyticsPage), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);

    for (final (label, page) in [
      ('Keçmiş tenderlər', PastTendersPage),
      ('Rəqiblər', CompetitorsPage),
      ('Sifarişçilər', BuyersPage),
    ]) {
      await _tap(tester, find.text(label));
      expect(find.byType(page), findsOneWidget, reason: label);
      await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
      expect(find.byType(page), findsNothing, reason: label);
      expect(find.byType(AnalyticsPage), findsOneWidget, reason: label);
    }
  });

  testWidgets('bildirişlər zəngdən açılır və geri qayıdır', (tester) async {
    await _boot(tester, {StorageKeys.onboardingDone: true, StorageKeys.user: _user(), StorageKeys.locale: 'az'});
    await _tap(tester, find.byIcon(Icons.notifications_none_rounded));
    expect(find.byType(NotificationsPage), findsOneWidget);
    expect(find.byType(FloatingNavBar), findsNothing);
    await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('"Kəşfiyyat" bağlıdırsa, menyuda "Bildirişlər" qalır', (tester) async {
    await _boot(
      tester,
      // Köhnə cavab serverin yenisi ilə əvəz olunur.
      {
        StorageKeys.onboardingDone: true,
        StorageKeys.user: _user(),
        StorageKeys.locale: 'az',
        StorageKeys.intelAvailable: true,
      },
      intel: false,
    );
    expect(_nav('Analitika'), findsNothing);
    await _tap(tester, _nav('Bildirişlər'));
    expect(find.byType(NotificationsPage), findsOneWidget);
    expect(find.byType(FloatingNavBar), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);

    // Zəng də eyni bölməyə aparır.
    await _tap(tester, _nav('Ana səhifə'));
    await _tap(tester, find.descendant(of: find.byType(HomePage), matching: find.byIcon(Icons.notifications_none_rounded)));
    expect(find.byType(FloatingNavBar), findsOneWidget);
    expect(find.byType(NotificationsPage), findsOneWidget);

    await _tap(tester, _nav('Kabinet'));
    expect(find.text('Kəşfiyyat', skipOffstage: false), findsNothing);
  });

  testWidgets('şirkət izlənir və vəziyyət profildə də görünür', (tester) async {
    await _boot(tester, {StorageKeys.onboardingDone: true, StorageKeys.user: _user(), StorageKeys.locale: 'az'});
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    GoRouter.of(tester.element(find.byType(Scaffold).last)).go(AppRoutes.competitors);
    await settle();
    expect(find.text('1 / 10'), findsOneWidget);
    await tester.tap(find.text('İzlə').first);
    await settle();
    expect(find.text('2 / 10'), findsOneWidget);

    await tester.tap(find.text('“Nümunə Tikinti” MMC').last);
    await settle();
    expect(find.byType(CompetitorPage), findsOneWidget);
    expect(find.text('İzlə'), findsNothing);
  });
}
