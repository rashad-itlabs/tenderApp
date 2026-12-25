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
import 'package:tender/features/auth/data/models/user_model.dart';
import 'package:tender/features/auth/presentation/pages/account_closed_page.dart';
import 'package:tender/features/auth/presentation/pages/login_page.dart';
import 'package:tender/features/auth/presentation/pages/restore_account_page.dart';
import 'package:tender/features/home/presentation/pages/home_page.dart';
import 'package:tender/features/profile/data/services/mock_profile_service.dart';
import 'package:tender/features/profile/data/services/profile_service.dart';
import 'package:tender/features/profile/domain/entities/account_deletion.dart';
import 'package:tender/features/profile/presentation/pages/delete_account_page.dart';
import 'package:tender/features/profile/presentation/pages/profile_page.dart';

class _Service extends MockProfileService {
  _Service({this.allowed = true, this.info});

  final bool allowed;
  final AccountDeletion? info;

  @override
  Future<bool> canDeleteAccount() async => allowed;

  @override
  Future<AccountDeletion> fetchDeletion() async => info ?? await super.fetchDeletion();
}

final _user = jsonEncode(
  const UserModel(
    id: '1001',
    fullName: 'Vəli Həsənov',
    email: 'eli@sirket.az',
    phone: '+994501234567',
    voen: '1402715001',
    companyName: '“Bakı İnşaat Qrupu” MMC',
    isVerified: true,
  ).toJson(),
);

void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> boot(WidgetTester tester, {bool signedIn = true, ProfileService? service}) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.onboardingDone: true,
      StorageKeys.locale: 'az',
      if (signedIn) StorageKeys.user: _user,
    });
    FlutterSecureStorage.setMockInitialValues({if (signedIn) TokenStore.key: 'mock-token-1'});
    await sl.reset();
    await configureDependencies(useMocks: true);
    if (service != null) {
      await sl.unregister<ProfileService>();
      sl.registerLazySingleton<ProfileService>(() => service);
    }
    await tester.pumpWidget(const TenderApp());
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final finder = find.text(label).last;
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
    expect(tester.takeException(), isNull);
  }

  Future<void> openProfile(WidgetTester tester) async {
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go(AppRoutes.profile);
    await settle(tester);
    expect(find.byType(ProfilePage), findsOneWidget);
  }

  Future<void> openDeletion(WidgetTester tester) async {
    await openProfile(tester);
    await tester.scrollUntilVisible(find.text('Hesabı sil'), 200, scrollable: find.byType(Scrollable).last);
    await tap(tester, 'Hesabı sil');
    expect(find.byType(DeleteAccountPage), findsOneWidget);
  }

  testWidgets('server icazə vermirsə, kabinetdə "Hesabı sil" yoxdur', (tester) async {
    await boot(tester, service: _Service(allowed: false));
    await openProfile(tester);
    await tester.scrollUntilVisible(find.text('Çıxış'), 200, scrollable: find.byType(Scrollable).last);
    expect(find.text('Hesabı sil', skipOffstage: false), findsNothing);
  });

  testWidgets('siyahılar, yanlış şifrə, silinmə, giriş ekranı', (tester) async {
    await boot(tester);
    await openDeletion(tester);
    expect(find.text('Silinəcək'), findsOneWidget);
    expect(find.text('Qalacaq'), findsOneWidget);
    expect(find.text('Saxlanmış tenderlər və axtarışlar'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tap(tester, 'Davam et');
    await tester.enterText(find.byType(TextField), 'wrong');
    await tap(tester, 'Hesabı sil');
    expect(find.text('Şifrə yanlışdır.'), findsOneWidget);
    expect(await sl<TokenStore>().read(), 'mock-token-1');

    await tester.enterText(find.byType(TextField), 'secret12');
    await tester.pump();
    expect(find.text('Şifrə yanlışdır.'), findsNothing);
    await tap(tester, 'Hesabı sil');
    expect(find.byType(AccountClosedPage), findsOneWidget);
    expect(find.byType(DeleteAccountPage), findsNothing);
    expect(find.textContaining('Bütün cihazlardan çıxış edildi'), findsOneWidget);
    expect(find.textContaining('fikrinizi dəyişsəniz'), findsOneWidget);
    expect(await sl<TokenStore>().read(), isNull);
    expect(sl<LocalStorage>().getString(StorageKeys.user), isNull);

    await tap(tester, 'Bağla');
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(AccountClosedPage), findsNothing);
  });

  testWidgets('geri: şifrədən siyahılara, siyahılardan kabinetə; şifrə boşalır', (tester) async {
    await boot(tester);
    await openDeletion(tester);
    await tap(tester, 'Davam et');
    await tester.enterText(find.byType(TextField), 'secret12');
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await settle(tester);
    expect(find.text('Silinəcək'), findsOneWidget);
    await tap(tester, 'Davam et');
    expect(tester.widget<TextField>(find.byType(TextField)).controller?.text, isEmpty);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await settle(tester);
    expect(find.byType(DeleteAccountPage), findsNothing);
    expect(find.byType(ProfilePage), findsOneWidget);
  });

  testWidgets('"Ləğv et" kabinetə qaytarır, hesab yerində qalır', (tester) async {
    await boot(tester);
    await openDeletion(tester);
    await tap(tester, 'Davam et');
    await tap(tester, 'Ləğv et');
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(await sl<TokenStore>().read(), 'mock-token-1');
  });

  testWidgets('komandanın rəhbəri: səbəb və iki düymə, şifrə istənilmir', (tester) async {
    await boot(
      tester,
      service: _Service(
        info: const AccountDeletion(
          refusal: DeletionRefusal.team,
          title: 'Hesabı hələ silmək olmaz',
          message: 'Əvvəlcə üzvləri komandadan çıxarın və ya bizə yazın.',
          teamNote: 'Komandada 3 aktiv üzv var.',
        ),
      ),
    );
    await openDeletion(tester);
    for (final text in [
      'Hesabı hələ silmək olmaz',
      'Komandada 3 aktiv üzv var.',
      'Əvvəlcə üzvləri komandadan çıxarın və ya bizə yazın.',
      'Komandaya keç',
      'Bizə yaz',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Davam et'), findsNothing);
  });

  testWidgets('paket və komanda üzvü: serverin qeydləri göstərilir, silmək olar', (tester) async {
    await boot(
      tester,
      service: _Service(
        info: const AccountDeletion(erase: ['Profil'], keep: ['Lövhə'], planNote: 'Pro aktivdir.', teamNote: 'Çıxacaqsınız.'),
      ),
    );
    await openDeletion(tester);
    expect(find.text('Pro aktivdir.'), findsOneWidget);
    expect(find.text('Çıxacaqsınız.'), findsOneWidget);
    expect(find.text('Davam et'), findsOneWidget);
  });

  group('silinmiş hesaba giriş', () {
    Future<void> signIn(WidgetTester tester) async {
      await boot(tester, signedIn: false);
      await tester.enterText(find.byType(TextField).first, 'deleted@tender.az');
      await tester.enterText(find.byType(TextField).last, 'secret12');
      await tap(tester, 'Daxil Ol');
      expect(find.byType(RestoreAccountPage), findsOneWidget);
      expect(find.text('Hesabınız silinməyə gözləyir'), findsOneWidget);
    }

    testWidgets('"Bərpa et" ana səhifəni açır', (tester) async {
      await signIn(tester);
      await tap(tester, 'Bərpa et');
      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(RestoreAccountPage), findsNothing);
      expect(find.text('Hesabınız bərpa olundu.'), findsOneWidget);
      expect(await sl<TokenStore>().read(), isNotNull);
    });

    testWidgets('"Çıxış" giriş ekranına qaytarır', (tester) async {
      await signIn(tester);
      await tap(tester, 'Çıxış');
      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(RestoreAccountPage), findsNothing);
      expect(await sl<TokenStore>().read(), isNull);
    });
  });

  testWidgets('kiçik ekran, iri şrift, açıq klaviatura: düymələrə çatmaq olur', (tester) async {
    await boot(tester);
    await openDeletion(tester);
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await settle(tester);
    expect(tester.takeException(), isNull);
    await tap(tester, 'Davam et');
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.enterText(find.byType(TextField), 'secret12');
    await settle(tester);
    expect(tester.takeException(), isNull);
    await tap(tester, 'Hesabı sil');
    tester.view.viewInsets = FakeViewPadding.zero;
    await settle(tester);
    expect(find.byType(AccountClosedPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
