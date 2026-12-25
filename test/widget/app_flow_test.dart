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
import 'package:tender/core/widgets/pinned_header_bar.dart';
import 'package:tender/features/auth/data/models/user_model.dart';
import 'package:tender/features/auth/domain/repositories/auth_repository.dart';
import 'package:tender/features/auth/presentation/pages/login_page.dart';
import 'package:tender/features/auth/presentation/widgets/otp_input.dart';
import 'package:tender/features/contacts/data/services/contacts_service.dart';
import 'package:tender/features/contacts/data/services/mock_contacts_service.dart';
import 'package:tender/features/contacts/domain/entities/contacts_directory.dart';
import 'package:tender/features/contacts/presentation/pages/contacts_page.dart';
import 'package:tender/features/contacts/presentation/widgets/contact_row_card.dart';
import 'package:tender/features/home/presentation/pages/home_page.dart';
import 'package:tender/features/intel/data/services/intel_service.dart';
import 'package:tender/features/intel/data/services/mock_intel_service.dart';
import 'package:tender/features/intel/domain/entities/intel.dart';
import 'package:tender/features/intel/presentation/pages/analytics_page.dart';
import 'package:tender/features/intel/presentation/pages/buyers_page.dart';
import 'package:tender/features/intel/presentation/pages/competitor_page.dart';
import 'package:tender/features/intel/presentation/pages/competitors_page.dart';
import 'package:tender/features/intel/presentation/pages/past_tenders_page.dart';
import 'package:tender/features/market/data/services/market_service.dart';
import 'package:tender/features/market/data/services/mock_market_service.dart';
import 'package:tender/features/market/domain/entities/contract.dart';
import 'package:tender/features/market/domain/entities/purchase_plan.dart';
import 'package:tender/features/market/presentation/pages/contracts_page.dart';
import 'package:tender/features/market/presentation/pages/plans_page.dart';
import 'package:tender/features/market/presentation/widgets/contract_card.dart';
import 'package:tender/features/market/presentation/widgets/plan_card.dart';
import 'package:tender/features/notifications/presentation/pages/notifications_page.dart';
import 'package:tender/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:tender/features/profile/presentation/pages/profile_edit_page.dart';
import 'package:tender/features/subscription/presentation/pages/pricing_page.dart';
import 'package:tender/features/tenders/data/services/mock/tender_mock_data.dart';
import 'package:tender/features/tenders/domain/entities/tender_contacts.dart';

/// Yalnız verilmiş bölmələri açıq olan hesab.
class _SomeSectionsService extends MockIntelService {
  _SomeSectionsService(this._sections);

  final MarketSections _sections;

  @override
  Future<MarketSections> fetchSections() async => _sections;
}

/// Paketsiz hesab: planların və bitən müqavilələrin yalnız ilk sətirləri gəlir, şərtlərə baxılmır.
class _FreeMarketService extends MockMarketService {
  static const _access = IntelAccess(paid: false, freeDays: 30);

  @override
  Future<PlanPage> fetchPlans(PlanFilter filter, int page) async {
    final all = await super.fetchPlans(const PlanFilter(), 1);
    return PlanPage(
      items: all.items.take(5).toList(),
      total: all.total,
      page: 1,
      pages: 1,
      access: _access,
      year: all.year,
      years: all.years,
      months: all.months,
      tiles: all.tiles,
    );
  }

  @override
  Future<ContractPage> fetchContracts(ContractFilter filter, int page) async {
    final all = await super.fetchContracts(ContractFilter(ending: filter.ending), 1);
    return ContractPage(
      items: all.items.take(5).toList(),
      total: all.total,
      page: 1,
      pages: 1,
      access: _access,
      ending: filter.ending,
      full: !filter.ending,
      sum: all.sum,
      kinds: all.kinds,
      minAmount: all.minAmount,
    );
  }
}

/// Paketsiz hesab: yalnız ümumi rəqəmlər və paket təklifi.
class _FreeContactsService extends MockContactsService {
  @override
  Future<ContactsPage> fetchContacts(ContactsFilter f, int page) async => ContactsPage(
        items: const [],
        total: 36,
        page: 1,
        pages: 1,
        access: const IntelAccess(paid: false, freeDays: 0),
        view: ContactsView.organisations,
        facts: MockContactsService.facts,
        limit: 0,
        refusal: const ContactsRefusal(
          message: 'Paketlə bunların hamısını görəcəksiniz',
          note: 'Gündə 50 təşkilat.',
          needsPlan: true,
        ),
      );
}

Future<void> _boot(WidgetTester tester, Map<String, Object> prefs, {MarketSections? sections, bool paid = true}) async {
  SharedPreferences.setMockInitialValues(prefs);
  FlutterSecureStorage.setMockInitialValues({if (prefs.containsKey(StorageKeys.user)) TokenStore.key: 'mock-token-1'});
  await sl.reset();
  await configureDependencies(useMocks: true);
  if (sections != null) {
    await sl.unregister<IntelService>();
    sl.registerLazySingleton<IntelService>(() => _SomeSectionsService(sections));
  }
  if (!paid) {
    await sl.unregister<MarketService>();
    sl.registerLazySingleton<MarketService>(_FreeMarketService.new);
    await sl.unregister<ContactsService>();
    sl.registerLazySingleton<ContactsService>(_FreeContactsService.new);
  }
  await tester.pumpWidget(const TenderApp());
  // Splash animasiyası + sessiyanın bərpası + ilk məlumatlar.
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

String _user({String fullName = 'Vəli Həsənov'}) => jsonEncode(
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

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await _settle(tester);
  expect(tester.takeException(), isNull);
}

/// Siyahını ilk uyğun sətrə qədər sürüşdürür; uyğun sətirlər bir neçə ola bilər.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 20 && finder.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -200));
    await tester.pump();
  }
  await Scrollable.ensureVisible(tester.element(finder.first), alignment: .5);
  await tester.pump();
}

void main() {
  testWidgets('dil seçilibsə, ilk açılışda onboarding göstərilir', (tester) async {
    await _boot(tester, {StorageKeys.locale: 'az'});
    expect(find.byType(OnboardingPage), findsOneWidget);
  });

  testWidgets('onboarding keçilibsə, giriş ekranı açılır', (tester) async {
    await _boot(tester, {StorageKeys.locale: 'az', StorageKeys.onboardingDone: true});
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('saxlanmış sessiya ilə birbaşa ana səhifə açılır', (tester) async {
    await _boot(tester, {StorageKeys.onboardingDone: true, StorageKeys.user: _user()});
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Əli Məmmədov'), findsOneWidget);
  });

  testWidgets('köhnə sessiyadakı ad "serverdən" yenilənir', (tester) async {
    await _boot(tester, {
      StorageKeys.onboardingDone: true,
      StorageKeys.user: _user(fullName: 'Vəli Həsənov'),
    });
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Əli Məmmədov'), findsOneWidget);
    expect(find.text('Vəli Həsənov'), findsNothing);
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
      ('Satınalma planları', PlansPage),
      ('Müqavilələr', ContractsPage),
      ('Əlaqələr', ContactsDirectoryPage),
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
      ('Satınalma planları', PlansPage),
      ('Müqavilələr', ContractsPage),
      ('Əlaqələr', ContactsDirectoryPage),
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
      sections: const MarketSections(),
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

  testWidgets('menyuda yalnız açıq olan bölmələr görünür', (tester) async {
    await _boot(
      tester,
      {StorageKeys.onboardingDone: true, StorageKeys.user: _user(), StorageKeys.locale: 'az'},
      sections: const MarketSections(contracts: true),
    );
    await _tap(tester, _nav('Kabinet'));
    expect(find.text('Müqavilələr', skipOffstage: false), findsOneWidget);
    expect(find.text('Satınalma planları', skipOffstage: false), findsNothing);
    expect(find.text('Rəqiblər', skipOffstage: false), findsNothing);
  });

  group('satınalma planları', () {
    Future<void> open(WidgetTester tester, {bool paid = true}) async {
      await _boot(
        tester,
        {StorageKeys.onboardingDone: true, StorageKeys.user: _user(), StorageKeys.locale: 'az'},
        paid: paid,
      );
      GoRouter.of(tester.element(find.byType(Scaffold).last)).go(AppRoutes.plans);
      await _settle(tester);
      expect(find.byType(PlansPage), findsOneWidget);
    }

    testWidgets('satınalma izlənir və "İzlədiklərim"də görünür', (tester) async {
      await open(tester);
      await _reveal(tester, find.byTooltip('İzlə'));
      await _tap(tester, find.byTooltip('İzlə').first);
      expect(find.byType(SnackBar), findsOneWidget);

      await _tap(tester, find.text('İzlədiklərim'));
      expect(find.byType(PlanCard, skipOffstage: false), findsNWidgets(2));
      // İzlənənlərdə server şərtlərə baxmır.
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('"Əvvəl necə alınıb" açılır', (tester) async {
      await open(tester);
      final link = find.text('Əvvəl necə alınıb');
      await _reveal(tester, link);
      await _tap(tester, link.first);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.descendant(of: find.byType(BottomSheet), matching: find.textContaining('“Nümunə Tikinti” MMC')), findsWidgets);
    });

    testWidgets('paketsiz hesab: axtarış və izləmə yoxdur, paket təklif olunur', (tester) async {
      await open(tester, paid: false);
      expect(find.text('Paket seç'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('İzlədiklərim'), findsNothing);
      expect(find.byType(PlanCard, skipOffstage: false), findsWidgets);
    });
  });

  group('müqavilələr', () {
    Future<void> open(WidgetTester tester, {bool paid = true}) async {
      await _boot(
        tester,
        {StorageKeys.onboardingDone: true, StorageKeys.user: _user(), StorageKeys.locale: 'az'},
        paid: paid,
      );
      GoRouter.of(tester.element(find.byType(Scaffold).last)).go(AppRoutes.contracts);
      await _settle(tester);
      expect(find.byType(ContractsPage), findsOneWidget);
    }

    testWidgets('"Tezliklə bitənlər": məktub açılır, ən az məbləğ dəyişir', (tester) async {
      await open(tester);
      await _tap(tester, find.text('Tezliklə bitənlər'));
      expect(find.byType(Switch), findsOneWidget);
      await _tap(tester, find.byType(Switch));
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      expect(find.byType(SnackBar), findsOneWidget);

      await _tap(tester, find.text('Dəyiş'));
      expect(find.byType(BottomSheet), findsOneWidget);
    });

    testWidgets('paketsiz hesab: bitənlərin yalnız ilk sətirləri', (tester) async {
      await open(tester, paid: false);
      // Son günlərin müqavilələrində axtarış işləyir.
      expect(find.byType(TextField), findsOneWidget);
      await _tap(tester, find.text('Tezliklə bitənlər'));
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(Switch), findsNothing);
      expect(find.text('Dəyiş'), findsNothing);
      expect(find.text('Paket seç'), findsOneWidget);
      expect(find.byType(ContractCard, skipOffstage: false), findsWidgets);
    });
  });

  group('əlaqələr', () {
    Future<void> open(WidgetTester tester, {bool paid = true}) async {
      await _boot(
        tester,
        {StorageKeys.onboardingDone: true, StorageKeys.user: _user(), StorageKeys.locale: 'az'},
        paid: paid,
      );
      GoRouter.of(tester.element(find.byType(Scaffold).last)).go(AppRoutes.contacts);
      await _settle(tester);
      expect(find.byType(ContactsDirectoryPage), findsOneWidget);
    }

    testWidgets('təşkilat düymə ilə açılır və "Bu gün açdıqlarım"da görünür', (tester) async {
      await open(tester);
      expect(find.textContaining('Bu gün açılıb: 0 / 50'), findsOneWidget);
      await _reveal(tester, find.text('Əlaqələri aç'));
      // Kartın özünə toxunmaq limiti azaltmır.
      await _tap(tester, find.textContaining('Son tender:').first);
      expect(find.byType(BottomSheet), findsNothing);

      await _tap(tester, find.text('Əlaqələri aç').first);
      final sheet = find.byType(BottomSheet);
      expect(find.descendant(of: sheet, matching: find.byIcon(Icons.call_outlined)), findsWidgets);
      expect(find.descendant(of: sheet, matching: find.textContaining('Bu gün açılıb: 1 / 50')), findsOneWidget);
      Navigator.of(tester.element(sheet)).pop();
      await _settle(tester);
      expect(find.text('Əlaqələrə bax'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Bu gün açdıqlarım'),
        100,
        scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
      );
      await _tap(tester, find.text('Bu gün açdıqlarım'));
      expect(find.byType(ContactRowCard, skipOffstage: false), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('paketsiz hesab: rəqəmlər və paket təklifi, pəncərə açılmır', (tester) async {
      await open(tester, paid: false);
      expect(find.textContaining('Paketlə bunların hamısını görəcəksiniz'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Vasitəçilər'), findsNothing);
      await _reveal(tester, find.text('Əlaqələri aç'));
      await tester.tap(find.text('Əlaqələri aç').first, warnIfMissed: false);
      await _settle(tester);
      expect(find.byType(BottomSheet), findsNothing);

      await tester.drag(find.byType(CustomScrollView).last, const Offset(0, 2000));
      await _settle(tester);
      await _tap(tester, find.text('Paket seç'));
      expect(find.byType(PricingPage), findsOneWidget);
    });
  });

  testWidgets('tenderdə əlaqələr yalnız düymə ilə açılır', (tester) async {
    await _boot(tester, {StorageKeys.onboardingDone: true, StorageKeys.user: _user(), StorageKeys.locale: 'az'});
    GoRouter.of(tester.element(find.byType(HomePage))).go(AppRoutes.tender(TenderMockData.all.last.id));
    await _settle(tester);
    final button = find.text('Əlaqələri aç');
    for (var i = 0; i < 20 && button.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -200));
      await tester.pump();
    }
    await Scrollable.ensureVisible(tester.element(button), alignment: .5);
    await tester.pump();
    expect(find.text('Aytən Quliyeva'), findsNothing);
    await _tap(tester, button);
    expect(find.text('Aytən Quliyeva'), findsOneWidget);
    expect(button, findsNothing);
  });

  testWidgets('kabinetdə siyahı sürüşəndə üst zolaq yaranır və sabit qalır', (tester) async {
    await _boot(tester, {StorageKeys.onboardingDone: true, StorageKeys.user: _user(), StorageKeys.locale: 'az'});
    await _tap(tester, _nav('Kabinet'));
    final bar = find.descendant(
      of: find.byType(PinnedHeaderBar),
      matching: find.ancestor(of: find.text('Şəxsi Kabinet'), matching: find.byType(Opacity)),
    );
    final list = find.descendant(of: find.byType(PinnedHeaderBar), matching: find.byType(ListView));
    expect(bar, findsNothing);

    for (var i = 0; i < 2; i++) {
      await tester.drag(list, const Offset(0, -200));
      await tester.pump(const Duration(seconds: 1));
      // Fon və ad tam görünür, fon ekranın ən yuxarısından başlayır.
      expect(tester.widgetList<Opacity>(bar).map((o) => o.opacity), [1, 1]);
      expect([for (var b = 0; b < 2; b++) tester.getTopLeft(bar.at(b))], contains(Offset.zero));
    }

    await tester.drag(list, const Offset(0, 1000));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(bar, findsNothing);
  });

  testWidgets('ana səhifə sürüşəndə üst zolaq yaranır, zəngi işləyir', (tester) async {
    await _boot(tester, {StorageKeys.onboardingDone: true, StorageKeys.user: _user(), StorageKeys.locale: 'az'});
    final title = find.descendant(of: find.byType(PinnedHeaderBar), matching: find.text('Ana səhifə'));
    expect(title, findsNothing);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pump(const Duration(seconds: 1));
    final bar = find.ancestor(of: title, matching: find.byType(Opacity));
    expect(tester.widgetList<Opacity>(bar).map((o) => o.opacity), [1, 1]);

    await _tap(tester, find.byIcon(Icons.notifications_none_rounded).last);
    expect(find.byType(NotificationsPage), findsOneWidget);
    await _tap(tester, find.byIcon(Icons.arrow_back_rounded));
    expect(title, findsOneWidget);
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

  group('profildə telefon nömrəsi', () {
    final dialog = find.byType(OtpInput);

    Future<void> open(WidgetTester tester, String phone) async {
      await _boot(tester, {StorageKeys.onboardingDone: true, StorageKeys.locale: 'az', StorageKeys.user: _user()});
      GoRouter.of(tester.element(find.byType(HomePage))).push(AppRoutes.profileEdit, extra: sl<AuthRepository>().currentUser);
      await _settle(tester);
      await tester.enterText(find.widgetWithText(TextField, '(50) 123-45-67'), phone);
      await _tap(tester, find.text('Yadda saxla'));
    }

    testWidgets('yeni nömrə yalnız düzgün koddan sonra dəyişir', (tester) async {
      await open(tester, '551112233');
      expect(dialog, findsOneWidget);
      expect(sl<AuthRepository>().currentUser?.phone, '+994501234567');

      await tester.enterText(find.descendant(of: dialog, matching: find.byType(TextField)), '000000');
      await _settle(tester);
      expect(find.text('Kod yanlışdır, yenidən yoxlayın'), findsOneWidget);
      final field = tester.widget<TextField>(find.descendant(of: dialog, matching: find.byType(TextField)));
      expect((field.controller?.text, field.focusNode?.hasFocus), ('', true));
      expect(sl<AuthRepository>().currentUser?.phone, '+994501234567');

      await tester.enterText(find.descendant(of: dialog, matching: find.byType(TextField)), '123456');
      await _settle(tester);
      expect(dialog, findsNothing);
      expect(sl<AuthRepository>().currentUser?.phone, '+994551112233');
      expect(find.text('Məlumatlar yadda saxlanıldı'), findsOneWidget);
      await _settle(tester);
      expect(find.byType(ProfileEditPage), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('pəncərə ləğv ediləndə nömrə köhnə qalır, forma açıqdır', (tester) async {
      await open(tester, '551112233');
      await _tap(tester, find.text('Ləğv et'));
      expect(dialog, findsNothing);
      expect(find.byType(ProfileEditPage), findsOneWidget);
      expect(sl<AuthRepository>().currentUser?.phone, '+994501234567');
    });

    testWidgets('nömrə dəyişməyibsə, pəncərə açılmır', (tester) async {
      await open(tester, '(50) 123-45-67');
      expect(dialog, findsNothing);
      await _settle(tester);
      expect(find.byType(ProfileEditPage), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('profildə e-poçt', () {
    final dialog = find.byType(OtpInput);
    // Ünvan sahənin həm mətnində, həm nümunəsindədir (eli@sirket.az).
    final email = find.widgetWithText(TextField, 'eli@sirket.az').first;

    Future<void> open(WidgetTester tester) async {
      await _boot(tester, {StorageKeys.onboardingDone: true, StorageKeys.locale: 'az', StorageKeys.user: _user()});
      GoRouter.of(tester.element(find.byType(HomePage))).push(AppRoutes.profileEdit, extra: sl<AuthRepository>().currentUser);
      await _settle(tester);
    }

    Future<void> type(WidgetTester tester, Finder finder, String text) async {
      await tester.ensureVisible(finder);
      await tester.enterText(finder, text);
      await _settle(tester);
    }

    testWidgets('yeni ünvan yalnız məktubdakı düzgün koddan sonra dəyişir', (tester) async {
      await open(tester);
      await type(tester, email, ' Yeni@Sirket.az ');
      await _tap(tester, find.text('Yadda saxla'));
      expect(dialog, findsOneWidget);
      expect(find.text('E-poçtu təsdiqləyin'), findsOneWidget);
      expect(find.text('yeni@sirket.az'), findsOneWidget);
      expect(find.text('Məktub görünmürsə, Spam qovluğuna baxın.'), findsOneWidget);
      expect(sl<AuthRepository>().currentUser?.email, 'eli@sirket.az');

      await tester.enterText(find.descendant(of: dialog, matching: find.byType(TextField)), '000000');
      await _settle(tester);
      expect(find.text('Kod yanlışdır, yenidən yoxlayın'), findsOneWidget);
      expect(sl<AuthRepository>().currentUser?.email, 'eli@sirket.az');

      await tester.enterText(find.descendant(of: dialog, matching: find.byType(TextField)), '123456');
      await _settle(tester);
      expect(dialog, findsNothing);
      expect(sl<AuthRepository>().currentUser?.email, 'yeni@sirket.az');
      expect(find.text('Məlumatlar yadda saxlanıldı'), findsOneWidget);
      await _settle(tester);
      expect(find.byType(ProfileEditPage), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('yarımçıq ünvan: sahənin altında səbəb, məktub getmir', (tester) async {
      await open(tester);
      await type(tester, email, 'yeni@');
      await _tap(tester, find.text('Yadda saxla'));
      expect(dialog, findsNothing);
      expect(find.text('Düzgün e-poçt ünvanı daxil edin'), findsOneWidget);
      expect(find.byType(ProfileEditPage), findsOneWidget);
    });

    testWidgets('nömrə də, ünvan da dəyişibsə, pəncərələr növbə ilə açılır', (tester) async {
      await open(tester);
      await type(tester, find.widgetWithText(TextField, '(50) 123-45-67').first, '551112233');
      await type(tester, email, 'yeni@sirket.az');
      await _tap(tester, find.text('Yadda saxla'));
      expect(find.text('Nömrəni təsdiqləyin'), findsOneWidget);
      await tester.enterText(find.descendant(of: dialog, matching: find.byType(TextField)), '123456');
      await _settle(tester);
      expect(find.text('E-poçtu təsdiqləyin'), findsOneWidget);
      expect(sl<AuthRepository>().currentUser?.phone, '+994551112233');

      // Ünvanın pəncərəsi bağlansa, nömrə artıq dəyişib, ünvan isə köhnə qalır.
      await _tap(tester, find.text('Ləğv et'));
      expect(dialog, findsNothing);
      expect(find.byType(ProfileEditPage), findsOneWidget);
      expect(sl<AuthRepository>().currentUser?.email, 'eli@sirket.az');

      // Təkrar yadda saxlama yalnız ünvana məktub göndərir.
      await _tap(tester, find.text('Yadda saxla'));
      expect(find.text('E-poçtu təsdiqləyin'), findsOneWidget);
      await tester.enterText(find.descendant(of: dialog, matching: find.byType(TextField)), '123456');
      await _settle(tester);
      expect(sl<AuthRepository>().currentUser?.email, 'yeni@sirket.az');
      await _settle(tester);
      expect(find.byType(ProfileEditPage), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
