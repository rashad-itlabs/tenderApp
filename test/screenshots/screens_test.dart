// Bütün ekranların real şriftlərlə PNG görüntülərini yaradır (dizaynla vizual müqayisə üçün).
//
//   flutter test test/screenshots --update-goldens
//
// Nəticə: test/screenshots/goldens/{light,dark,ru}/*.png
// Adi `flutter test` zamanı bu testlər buraxılır (skip).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tender/app/app.dart';
import 'package:tender/app/di/injection.dart';
import 'package:tender/app/router/app_routes.dart';
import 'package:tender/core/network/token_store.dart';
import 'package:tender/core/storage/local_storage.dart';
import 'package:tender/features/auth/data/models/user_model.dart';
import 'package:tender/features/auth/domain/entities/user.dart';
import 'package:tender/features/auth/presentation/widgets/otp_input.dart';
import 'package:tender/features/market/domain/entities/contract.dart';
import 'package:tender/features/market/presentation/bloc/market_blocs.dart';
import 'package:tender/features/market/presentation/widgets/contract_card.dart';
import 'package:tender/features/market/presentation/widgets/plan_card.dart';
import 'package:tender/features/market/presentation/widgets/purchase_history_sheet.dart';
import 'package:tender/features/profile/domain/entities/contact_code.dart';
import 'package:tender/features/profile/presentation/widgets/contact_code_dialog.dart';
import 'package:tender/features/subscription/domain/entities/subscription_plan.dart';
import 'package:tender/features/subscription/presentation/payment_args.dart';
import 'package:tender/features/tenders/data/services/mock/tender_mock_data.dart';
import 'package:tender/features/tenders/presentation/bloc/tender_list/tender_list_bloc.dart';
import 'package:tender/features/tenders/presentation/pages/tender_list_page.dart';

const _flutterMaterialIcons = '/development/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';

Future<void> _loadFonts() async {
  for (final family in ['PlusJakartaSans', 'Manrope']) {
    final loader = FontLoader(family);
    for (final w in [400, 500, 600, 700, 800]) {
      loader.addFont(rootBundle.load('assets/fonts/$family-$w.ttf'));
    }
    await loader.load();
  }
  final icons = FontLoader('MaterialIcons');
  try {
    icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  } catch (_) {
    final home = Platform.environment['HOME'] ?? '';
    final bytes = File('$home$_flutterMaterialIcons').readAsBytesSync();
    final fallback = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(bytes)));
    await fallback.load();
  }
}

String _user() => jsonEncode(
      const UserModel(
        id: '1001',
        fullName: 'Əli Məmmədov',
        email: 'eli@sirket.az',
        phone: '+994501234567',
        voen: '1402715001',
        companyName: '“Bakı İnşaat Qrupu” MMC',
        isVerified: true,
      ).toJson(),
    );

class _Shooter {
  _Shooter(this.tester, this.folder);

  final WidgetTester tester;
  final String folder;

  Future<void> boot(Map<String, Object> prefs, {Duration settle = const Duration(seconds: 6)}) async {
    final view = tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3
      ..padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3)
      ..viewPadding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
    addTearDown(view.reset);
    // Testlərdə kölgələr default olaraq bulanıqlıqsız çəkilir; real görünüş üçün söndürürük.
    debugDisableShadows = false;

    SharedPreferences.setMockInitialValues(prefs);
    FlutterSecureStorage.setMockInitialValues({if (prefs.containsKey(StorageKeys.user)) TokenStore.key: 'mock-token-1'});
    await sl.reset();
    await configureDependencies(useMocks: true);
    await tester.pumpWidget(const TenderApp());
    await wait(settle);
  }

  Future<void> wait(Duration total) async {
    const step = Duration(milliseconds: 100);
    for (var t = Duration.zero; t < total; t += step) {
      await tester.pump(step);
    }
  }

  BuildContext get _ctx => tester.element(find.byType(Scaffold).last);

  Future<void> go(String location, {Object? extra}) async {
    GoRouter.of(_ctx).go(location, extra: extra);
    await wait(const Duration(seconds: 2));
  }

  Future<void> shot(String name) async {
    await expectLater(find.byType(TenderApp), matchesGoldenFile('goldens/$folder/$name.png'));
  }

  /// "Kəşfiyyat" bölməsi; uzun ekranlar bütöv görünsün deyə, pəncərə hündürdür.
  Future<void> intel() async {
    await go(AppRoutes.pastTenders);
    await shot('18-kecmis-tenderler');
    await go(AppRoutes.competitors);
    await shot('19-reqibler');
    await go(AppRoutes.buyers);
    await shot('20-sifarisciler');
    tester.view.physicalSize = const Size(1170, 8400);
    await go(AppRoutes.competitor('“Nümunə Tikinti” MMC'));
    await shot('21-reqib-profili');
    await go(AppRoutes.buyer('Sınaq Təhsil Mərkəzi'));
    await shot('22-sifarisci-profili');
    await go(AppRoutes.analytics);
    await shot('23-bazar-analitikasi');
    tester.view.physicalSize = const Size(1170, 2532);
    await wait(const Duration(milliseconds: 200));
  }

  /// Satınalma planları və müqavilələr.
  Future<void> market() async {
    tester.view.physicalSize = const Size(1170, 4200);
    await go(AppRoutes.plans);
    await shot('24-satinalma-planlari');
    final bloc = tester.element(find.byType(PlanCard).first).read<PlansBloc>();
    showPurchaseHistory(tester.element(find.byType(PlanCard).first), bloc.state.items.firstWhere((line) => line.id.isOdd));
    await wait(const Duration(seconds: 2));
    await shot('25-evvel-nece-alinib');
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await wait(const Duration(seconds: 1));
    await go(AppRoutes.contracts);
    await shot('26-muqavileler');
    tester.element(find.byType(ContractCard).first).read<ContractsBloc>().add(
          const IntelListFilterChanged(ContractFilter(ending: true)),
        );
    await wait(const Duration(seconds: 2));
    await shot('27-tezlikle-bitenler');
    tester.view.physicalSize = const Size(1170, 2532);
    await wait(const Duration(milliseconds: 200));
  }

  Future<void> finish() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await wait(const Duration(seconds: 2));
    debugDisableShadows = true;
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
  });

  final skip = !autoUpdateGoldenFiles;

  for (final (folder, theme, locale) in [('light', 'light', 'az'), ('dark', 'dark', 'az'), ('ru', 'light', 'ru')]) {
    testWidgets('$folder: giriş axını', skip: skip, (tester) async {
      final s = _Shooter(tester, folder);
      await s.boot({StorageKeys.themeMode: theme, StorageKeys.locale: locale}, settle: const Duration(milliseconds: 900));
      await s.shot('01-splash');
      await s.wait(const Duration(seconds: 4));
      await s.shot('02-onboarding');
      await s.go(AppRoutes.login);
      await s.shot('03-giris');
      await s.go(AppRoutes.register);
      await s.shot('04-qeydiyyat');
      await s.go(
        AppRoutes.verification,
        extra: const RegistrationTicket(
          email: 'eli@sirket.az',
          maskedPhone: '+994 (50) ***-**-67',
          otpValidFor: Duration(minutes: 5),
          resendAfter: Duration(minutes: 1),
        ),
      );
      await s.shot('05-tesdiq');
      await s.finish();
    });
  }

  for (final theme in ['light', 'dark']) {
    testWidgets('$theme: dil seçimi', skip: skip, (tester) async {
      final s = _Shooter(tester, theme);
      await s.boot({StorageKeys.themeMode: theme});
      await s.shot('44-dil-secimi');
      await s.finish();
    });
  }

  for (final theme in ['light', 'dark']) {
    testWidgets('$theme: tətbiq', skip: skip, (tester) async {
      final s = _Shooter(tester, theme);
      await s.boot({
        StorageKeys.themeMode: theme,
        StorageKeys.locale: 'az',
        StorageKeys.onboardingDone: true,
        StorageKeys.user: _user(),
      });
      await s.shot('06-ana-sehife');
      await s.go(AppRoutes.tenders);
      await s.shot('07-canli-tenderler');

      tester.element(find.byType(TenderListPage)).read<TenderListBloc>().add(
            const TenderListUiRequested(TenderListUiRequest.filters),
          );
      await s.wait(const Duration(seconds: 2));
      await s.shot('08-filtrler');
      Navigator.of(tester.element(find.byType(BottomSheet))).pop();
      await s.wait(const Duration(seconds: 1));

      final tender = TenderMockData.all.firstWhere((t) => t.title.startsWith('Müəssisənin'));
      await s.go(AppRoutes.tender(tender.id));
      await s.shot('09-tender-detali');
      await s.go(AppRoutes.notifications);
      await s.shot('10-bildirisler');
      await s.go(AppRoutes.categories);
      await s.shot('11-kateqoriyalar');
      await s.go(AppRoutes.pricing);
      await s.shot('12-tarifler');
      await s.go(
        AppRoutes.payment,
        extra: const PaymentArgs(plan: PlanCode.pro, period: BillingPeriod.monthly),
      );
      await s.shot('13-odenis');
      await s.go(AppRoutes.profile);
      await s.shot('14-sexsi-kabinet');
      await s.go(AppRoutes.faq);
      await s.shot('15-sual-cavab');
      await s.go(AppRoutes.payments);
      await s.shot('16-odenis-tarixcesi');
      await s.go(
        AppRoutes.profileEdit,
        extra: const User(
          id: '1001',
          fullName: 'Əli Məmmədov',
          email: 'eli@sirket.az',
          phone: '+994501234567',
          voen: '1402715001',
          companyName: '“Bakı İnşaat Qrupu” MMC',
        ),
      );
      await s.shot('17-sirket-melumatlari');
      await s.intel();
      await s.finish();
    });
  }

  for (final (folder, theme, locale) in [('light', 'light', 'az'), ('dark', 'dark', 'az'), ('ru', 'light', 'ru')]) {
    testWidgets('$folder: planlar və müqavilələr', skip: skip, (tester) async {
      final s = _Shooter(tester, folder);
      await s.boot({
        StorageKeys.themeMode: theme,
        StorageKeys.locale: locale,
        StorageKeys.onboardingDone: true,
        StorageKeys.user: _user(),
      });
      await s.market();
      await s.finish();
    });
  }

  for (final (folder, theme, locale) in [('light', 'light', 'az'), ('dark', 'dark', 'az'), ('ru', 'light', 'ru')]) {
    testWidgets('$folder: yeni nömrənin kodu', skip: skip, (tester) async {
      final s = _Shooter(tester, folder);
      await s.boot({
        StorageKeys.themeMode: theme,
        StorageKeys.locale: locale,
        StorageKeys.onboardingDone: true,
        StorageKeys.user: _user(),
      });
      const code = ContactCode(
        channel: ContactChannel.phone,
        to: '+994 (55) 123-45-67',
        validFor: Duration(minutes: 5),
        resendAfter: Duration(minutes: 1),
      );
      showContactCodeDialog(tester.element(find.byType(Scaffold).last), code);
      await s.wait(const Duration(seconds: 1));
      final input = find.descendant(of: find.byType(OtpInput), matching: find.byType(EditableText));
      await tester.enterText(input, '482');
      await s.wait(const Duration(seconds: 1));
      await s.shot('28-nomre-kodu');
      await tester.enterText(input, '000000');
      await s.wait(const Duration(seconds: 1));
      await s.shot('29-nomre-kodu-yanlis');
      await s.finish();
    });
  }

  for (final (folder, theme, locale) in [('light', 'light', 'az'), ('dark', 'dark', 'az'), ('ru', 'light', 'ru')]) {
    testWidgets('$folder: yeni e-poçtun kodu', skip: skip, (tester) async {
      final s = _Shooter(tester, folder);
      await s.boot({
        StorageKeys.themeMode: theme,
        StorageKeys.locale: locale,
        StorageKeys.onboardingDone: true,
        StorageKeys.user: _user(),
      });
      const code = ContactCode(
        channel: ContactChannel.email,
        to: 'yeni.unvan@sirket.az',
        validFor: Duration(minutes: 15),
        resendAfter: Duration(minutes: 1),
      );
      showContactCodeDialog(tester.element(find.byType(Scaffold).last), code);
      await s.wait(const Duration(seconds: 1));
      final input = find.descendant(of: find.byType(OtpInput), matching: find.byType(EditableText));
      await tester.enterText(input, '482');
      await s.wait(const Duration(seconds: 1));
      await s.shot('30-epoct-kodu');
      await s.finish();
    });
  }

  for (final (folder, theme, locale) in [('light', 'light', 'az'), ('dark', 'dark', 'az'), ('ru', 'light', 'ru')]) {
    testWidgets('$folder: pulsuz günlər', skip: skip, (tester) async {
      final s = _Shooter(tester, folder);
      final now = DateTime.now();
      await s.boot({
        StorageKeys.themeMode: theme,
        StorageKeys.locale: locale,
        StorageKeys.onboardingDone: true,
        StorageKeys.user: _user(),
        StorageKeys.mockSeeded: true,
        StorageKeys.mockSubscription: jsonEncode({
          'plan': 'enterprise',
          'period': 'monthly',
          'started_at': now.subtract(const Duration(days: 2)).toIso8601String(),
          'expires_at': now.add(const Duration(days: 5)).toIso8601String(),
          'trial': true,
        }),
      });
      await s.shot('32-pulsuz-ana-sehife');
      await s.go(AppRoutes.profile);
      await s.shot('33-pulsuz-kabinet');
      tester.view.physicalSize = const Size(1170, 4200);
      await s.go(AppRoutes.pricing);
      await s.shot('34-pulsuz-paketler');
      tester.view.physicalSize = const Size(1170, 2532);
      await s.go(
        AppRoutes.payment,
        extra: const PaymentArgs(plan: PlanCode.pro, period: BillingPeriod.monthly),
      );
      await s.shot('35-pulsuz-odenis');
      await s.finish();
    });
  }

  testWidgets('ru: əsas ekranlar', skip: skip, (tester) async {
    final s = _Shooter(tester, 'ru');
    await s.boot({
      StorageKeys.themeMode: 'light',
      StorageKeys.locale: 'ru',
      StorageKeys.onboardingDone: true,
      StorageKeys.user: _user(),
    });
    await s.shot('06-ana-sehife');
    await s.go(AppRoutes.tenders);
    await s.shot('07-canli-tenderler');
    await s.go(AppRoutes.pricing);
    await s.shot('12-tarifler');
    await s.go(
      AppRoutes.payment,
      extra: const PaymentArgs(plan: PlanCode.pro, period: BillingPeriod.monthly),
    );
    await s.shot('13-odenis');
    await s.go(AppRoutes.profile);
    await s.shot('14-sexsi-kabinet');
    await s.go(AppRoutes.faq);
    await s.shot('15-sual-cavab');
    await s.intel();
    await s.go(AppRoutes.login);
    await s.finish();
  });
}
