import 'dart:convert';
import 'dart:ui' show LocaleStringAttribute, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tender/app/app.dart';
import 'package:tender/app/di/injection.dart';
import 'package:tender/core/analytics/app_events.dart';
import 'package:tender/core/network/token_store.dart';
import 'package:tender/core/storage/local_storage.dart';
import 'package:tender/core/widgets/app_card.dart';
import 'package:tender/features/auth/data/models/user_model.dart';
import 'package:tender/features/auth/presentation/pages/login_page.dart';
import 'package:tender/features/home/presentation/pages/home_page.dart';
import 'package:tender/features/onboarding/presentation/pages/language_page.dart';
import 'package:tender/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:tender/features/settings/domain/repositories/settings_repository.dart';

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

Future<void> _settle(WidgetTester tester, [int times = 10]) async {
  for (var i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Tətbiqi açır; telefonun yaddaşı əvvəlki açılışdan qalır.
Future<void> _open(WidgetTester tester, {bool signedIn = false}) async {
  FlutterSecureStorage.setMockInitialValues({if (signedIn) TokenStore.key: 'mock-token-1'});
  await tester.pumpWidget(const SizedBox.shrink());
  await sl.reset();
  await configureDependencies(useMocks: true);
  await tester.pumpWidget(const TenderApp());
  await _settle(tester, 20);
}

Future<void> _choose(WidgetTester tester, String name) async {
  await tester.ensureVisible(find.text(name));
  await tester.tap(find.text(name));
  await _settle(tester);
  expect(tester.takeException(), isNull);
}

String? get _saved => sl<SettingsRepository>().languageCode;

void main() {
  testWidgets('ilk açılış: əvvəlcə dil, sonra tanışlıq; ikinci açılışda dil soruşulmur', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _open(tester);
    expect(find.byType(LanguagePage), findsOneWidget);
    for (final text in ['Dili seçin', 'Выберите язык', 'Choose a language', 'Azərbaycan', 'Русский', 'English']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(sl<AppEvents>().screenShown, AppScreen.language);
    expect(_saved, isNull);

    await _choose(tester, 'Русский');
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.text('Пропустить'), findsOneWidget);
    expect(_saved, 'ru');
    expect(sl<AppEvents>().screenShown, AppScreen.onboarding);

    await _open(tester);
    expect(find.byType(LanguagePage), findsNothing);
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.text('Пропустить'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_rounded), findsNothing);
  });

  testWidgets('dil seçilməyibsə, növbəti açılışda yenə soruşulur', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _open(tester);
    await _open(tester);
    expect(find.byType(LanguagePage), findsOneWidget);
    expect(_saved, isNull);
  });

  testWidgets('tanışlıq keçilibsə, seçimdən sonra giriş açılır', (tester) async {
    SharedPreferences.setMockInitialValues({StorageKeys.onboardingDone: true});
    await _open(tester);
    await _choose(tester, 'English');
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('Log in to your account'), findsOneWidget);
    expect(_saved, 'en');
  });

  testWidgets('hesaba daxil olub, dil seçməyib: birbaşa ana səhifə', (tester) async {
    SharedPreferences.setMockInitialValues({StorageKeys.user: _user()});
    await _open(tester, signedIn: true);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(LanguagePage), findsNothing);
  });

  testWidgets('telefon almancadır: dil ekranı eynidir, heç nə seçilmiş deyil', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('de', 'DE')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    SharedPreferences.setMockInitialValues({});
    await _open(tester);
    expect(find.byType(LanguagePage), findsOneWidget);
    expect(_saved, isNull);
    final handle = tester.ensureSemantics();
    for (final name in SupportedLanguages.nativeNames.values) {
      expect(tester.getSemantics(find.text(name)).flagsCollection.isSelected, Tristate.none, reason: name);
    }
    handle.dispose();
    await _choose(tester, 'Azərbaycan');
    expect(find.text('Keç'), findsOneWidget);
    expect(_saved, 'az');
  });

  testWidgets('səhv dil: tanışlıqdan "Geri" ilə qayıdıb dəyişmək olur', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _open(tester);
    await _choose(tester, 'English');
    expect(find.text('Skip'), findsOneWidget);

    // Ekrandakı ox.
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await _settle(tester);
    expect(find.byType(LanguagePage), findsOneWidget);
    expect(find.byType(OnboardingPage), findsNothing);
    await _choose(tester, 'Русский');
    expect(find.text('Пропустить'), findsOneWidget);

    // Telefonun "Geri" düyməsi.
    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.byType(LanguagePage), findsOneWidget);
    await _choose(tester, 'Azərbaycan');
    expect(find.text('Keç'), findsOneWidget);
    expect(_saved, 'az');

    await tester.tap(find.text('Keç'));
    await _settle(tester);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('ekran oxuyucusu: hər düymənin adı öz dilindədir', (tester) async {
    final handle = tester.ensureSemantics();
    SharedPreferences.setMockInitialValues({});
    await _open(tester);
    for (final MapEntry(key: code, value: name) in SupportedLanguages.nativeNames.entries) {
      final node = tester.getSemantics(find.text(name));
      expect(node, containsSemantics(label: name, isButton: true, hasTapAction: true), reason: name);
      final locales = node.attributedLabel.attributes.whereType<LocaleStringAttribute>();
      expect([for (final a in locales) a.locale], [Locale(code)], reason: name);
    }
    handle.dispose();
  });

  for (final theme in ['light', 'dark']) {
    for (final (size, scale) in [
      (const Size(320, 568), 1.0),
      (const Size(320, 568), 2.0),
      (const Size(320, 568), 3.2),
      (const Size(360, 640), 1.0),
      (const Size(390, 844), 2.0),
    ]) {
      testWidgets('$theme, ${size.width.toInt()} px, şrift ×$scale: hamısı sığır və basılır', (tester) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        SharedPreferences.setMockInitialValues({StorageKeys.themeMode: theme, StorageKeys.onboardingDone: true});
        await _open(tester);
        // Şrift bu ekranda böyüdülür: splash-ın yerləşməsi burada yoxlanmır.
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await _settle(tester);
        expect(find.byType(LanguagePage), findsOneWidget);
        expect(tester.takeException(), isNull);
        // Adi şriftdə üç düymə də sürüşdürmədən görünür.
        if (scale == 1) expect(tester.getBottomRight(find.byType(AppCard).last).dy, lessThan(size.height - 20));
        await tester.ensureVisible(find.text('English'));
        await tester.tap(find.text('English'));
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(_saved, 'en');
      });
    }
  }
}
