import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tender/app/app.dart';
import 'package:tender/app/di/injection.dart';
import 'package:tender/core/network/token_store.dart';
import 'package:tender/core/storage/local_storage.dart';
import 'package:tender/features/auth/data/models/user_model.dart';
import 'package:tender/features/auth/presentation/pages/login_page.dart';
import 'package:tender/features/home/presentation/pages/home_page.dart';
import 'package:tender/features/onboarding/presentation/pages/onboarding_page.dart';

Future<void> _boot(WidgetTester tester, Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  FlutterSecureStorage.setMockInitialValues({if (prefs.containsKey(StorageKeys.user)) TokenStore.key: 'mock-token-1'});
  await sl.reset();
  await configureDependencies(useMocks: true);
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
}
