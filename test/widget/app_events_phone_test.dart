import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tender/app/app.dart';
import 'package:tender/app/di/injection.dart';
import 'package:tender/app/router/app_routes.dart';
import 'package:tender/core/analytics/app_events.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/l10n/generated/app_localizations.dart';
import 'package:tender/core/network/api_client.dart';
import 'package:tender/core/network/token_store.dart';
import 'package:tender/core/storage/local_storage.dart';
import 'package:tender/core/theme/app_theme.dart';
import 'package:tender/core/utils/json_x.dart';
import 'package:tender/core/widgets/floating_nav_bar.dart';
import 'package:tender/features/auth/data/models/user_model.dart';
import 'package:tender/features/auth/domain/entities/user.dart';
import 'package:tender/features/auth/presentation/pages/register_page.dart';
import 'package:tender/features/auth/presentation/pages/verification_page.dart';
import 'package:tender/features/auth/presentation/widgets/otp_input.dart';
import 'package:tender/features/intel/data/services/intel_service.dart';
import 'package:tender/features/intel/data/services/mock_intel_service.dart';
import 'package:tender/features/intel/domain/entities/intel.dart';
import 'package:tender/features/intel/domain/entities/past_tender.dart';
import 'package:tender/features/notifications/data/push/push_messaging.dart';
import 'package:tender/features/notifications/data/push/push_service.dart';
import 'package:tender/features/notifications/data/push_api.dart';
import 'package:tender/features/tenders/data/models/tender_model.dart';
import 'package:tender/features/tenders/data/services/mock_tender_service.dart';
import 'package:tender/features/tenders/data/services/tender_service.dart';
import 'package:tender/features/tenders/presentation/widgets/tender_card.dart';

/// Uydurma server: hadisələri yazır; əlaqə yoxdursa, sorğu çatmır.
class _Server implements AppEventsApi {
  bool online = true;
  final bodies = <Json>[];
  final steps = <String>[];

  List<Json> get events => [for (final b in bodies) ...(b['events'] as List).cast<Json>()];

  @override
  Future<bool?> enabled() async => online ? true : null;

  @override
  Future<bool> send(Json body) async {
    if (!online) return false;
    bodies.add(body);
    return true;
  }

  @override
  Future<void> registerStep(String step) async => steps.add(step);

  @override
  Future<void> clientEvent(Json body) async {}
}

/// Telefonun push sistemi: icazə verilmir, toxunuşlar testdən gəlir.
class _Messaging implements PushMessaging {
  _Messaging(this._launch);

  final PushMessage? _launch;
  final taps = StreamController<PushMessage>.broadcast();

  @override
  String get platform => 'android';

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get tokenRefresh => const Stream.empty();

  @override
  Stream<PushMessage> get foreground => const Stream.empty();

  @override
  Stream<PushMessage> get opened => taps.stream;

  @override
  Future<PushMessage?> initial() async => _launch;
}

/// İnternet söndürülə bilən tenderlər.
class _Tenders extends MockTenderService {
  _Tenders(super.storage);

  bool offline = false;

  @override
  Future<TenderModel> fetchTender(String id) async {
    if (offline) throw const AppException(FailureCode.network);
    return super.fetchTender(id);
  }
}

/// Starter paketi: keçmiş tenderlər paketdə yoxdur.
class _Starter extends MockIntelService {
  @override
  Future<IntelPage<PastTender>> fetchPastTenders(PastTenderFilter f, int page) async =>
      throw const AppException(FailureCode.subscriptionRequired, null, null, 403);
}

String get _user => jsonEncode(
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

Finder _nav(String label) =>
    find.descendant(of: find.byType(FloatingNavBar), matching: find.bySemanticsLabel(RegExp('^$label')));

Future<void> _settle(WidgetTester tester, [int times = 10]) async {
  for (var i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Hadisə qısa yazılışda: `app_screen:tenders`, `app_error:tender:net`.
String _short(Json e) => [
      e['event'],
      e['from'] ?? e['screen'] ?? e['answer'] ?? e['kind'] ?? e['what'],
      ?e['code'],
    ].join(':');

/// Tətbiq nümunə servisləri ilə; hadisələr [server]-ə, saat testin saatıdır.
Future<({_Messaging messaging, _Tenders tenders, Future<List<String>> Function() delivered})> _boot(
  WidgetTester tester,
  _Server server, {
  required bool signedIn,
  PushMessage? launch,
}) async {
  SharedPreferences.setMockInitialValues({
    StorageKeys.onboardingDone: true,
    if (signedIn) StorageKeys.user: _user,
    StorageKeys.locale: 'az',
  });
  FlutterSecureStorage.setMockInitialValues({if (signedIn) TokenStore.key: 'mock-token-1'});
  await sl.reset();
  await configureDependencies(useMocks: true);
  final messaging = _Messaging(launch);
  final tenders = _Tenders(sl());
  await sl.unregister<TenderService>();
  sl.registerLazySingleton<TenderService>(() => tenders);
  await sl.unregister<IntelService>();
  sl.registerLazySingleton<IntelService>(_Starter.new);
  await sl.unregister<PushService>();
  sl.registerLazySingleton<PushService>(
    () => FirebasePushService(
      messaging,
      PushApi(ApiClient(Dio())),
      onPermission: (granted) => sl<AppEvents>().pushAnswer(granted: granted),
    ),
  );
  await sl.unregister<AppEvents>();
  final start = tester.binding.clock.now();
  sl.registerLazySingleton<AppEvents>(
    () => AppEvents(
      server,
      sl(),
      os: 'android',
      clock: () => tester.binding.clock.now().difference(start),
      wall: () => tester.binding.clock.now(),
      version: () async => '1.0.2+15',
    ),
  );

  var seen = 0;
  // Göndərilməmişləri göndərir; serverə indiyədək çatmamış hadisələr.
  Future<List<String>> delivered() async {
    sl<AppEvents>().flush();
    await tester.pump();
    final all = [for (final e in server.events) _short(e)];
    final fresh = all.sublist(seen);
    seen = all.length;
    return fresh;
  }

  await tester.pumpWidget(const TenderApp());
  await _settle(tester, 30);
  return (messaging: messaging, tenders: tenders, delivered: delivered);
}

void main() {
  late _Server server;

  setUp(() => server = _Server());

  // Telefonda əl ilə yoxlamanın addımları, eyni ardıcıllıqla.
  testWidgets('telefonda yoxlama: hər addımın hadisəsi bir dəfə gəlir', (tester) async {
    // 1. Tətbiq bağlıdır, nişandan açılır. Bildirişlərə icazə soruşulur (cavab: yox).
    final (:messaging, :tenders, :delivered) = await _boot(tester, server, signedIn: true);
    expect(await delivered(), ['app_open:icon', 'app_push_ask:no', 'app_screen:home']);
    expect(server.events.first['first'], 1);
    expect(server.bodies.first['v'], '1.0.2+15');

    // 2. Alt menyunun bütün bölmələri.
    for (final label in ['Tenderlər', 'Analitika', 'Seçilmişlər', 'Kabinet', 'Ana səhifə']) {
      await tester.tap(_nav(label));
      await _settle(tester);
    }
    expect(await delivered(), [
      'app_screen:tenders',
      'app_screen:analytics',
      'app_screen:saved',
      'app_screen:profile',
      'app_screen:home',
    ]);

    // 3. Tender açılır, geri.
    await tester.tap(_nav('Tenderlər'));
    await _settle(tester);
    await tester.tap(find.byType(TenderCard).first);
    await _settle(tester);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await _settle(tester);
    expect(await delivered(), ['app_screen:tenders', 'app_screen:tender', 'app_screen:tenders']);

    // 4. İnternet yoxdur: tender açılmır, hadisə gözləyir; internet qayıdanda bir dəfə gəlir.
    server.online = false;
    tenders.offline = true;
    await tester.tap(find.byType(TenderCard).first);
    await _settle(tester);
    await tester.pump(const Duration(seconds: 25));
    expect(await delivered(), isEmpty);
    server.online = true;
    tenders.offline = false;
    expect(await delivered(), ['app_screen:tender', 'app_error:tender:net']);
    expect(server.events.last['ago'], greaterThanOrEqualTo(25));
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await _settle(tester);
    expect(await delivered(), ['app_screen:tenders']);

    // 5. Starter: paketdə olmayan bölmə.
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go(AppRoutes.pastTenders);
    await _settle(tester);
    expect(await delivered(), ['app_screen:past_tenders', 'app_stop:section']);

    // 6. Bildirişə toxunuş: tender açılır.
    messaging.taps.add(const PushMessage(data: {'kind': 'deadline', 'tender_id': '900000101'}));
    await _settle(tester);
    expect(await delivered(), ['app_push_open:deadline', 'app_screen:tender']);

    // Heç bir hadisə iki dəfə gəlməyib.
    await tester.pump(const Duration(seconds: 30));
    expect(await delivered(), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bağlı tətbiqi bildiriş açıb: açılış bildirişdəndir, bir dəfə', (tester) async {
    final (messaging: _, tenders: _, :delivered) = await _boot(
      tester,
      server,
      signedIn: true,
      launch: const PushMessage(data: {'kind': 'deadline', 'tender_id': '900000101'}),
    );
    final events = await delivered();
    expect(events.first, 'app_open:push');
    expect(events, containsAll(['app_push_open:deadline', 'app_screen:tender']));
    expect(events.where((e) => e.startsWith('app_open')), hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('telefonda yoxlama: giriş ekranı, sonra giriş', (tester) async {
    final (messaging: _, tenders: _, :delivered) = await _boot(tester, server, signedIn: false);
    expect(await delivered(), ['app_open:icon', 'app_screen:login']);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'eli@sirket.az');
    await tester.enterText(fields.at(1), 'sirr-12345');
    await tester.tap(find.text('Daxil Ol'));
    await _settle(tester, 20);
    expect(await delivered(), unorderedEquals(['app_push_ask:no', 'app_screen:home']));

    await tester.pump(const Duration(seconds: 30));
    expect(await delivered(), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('qeydiyyatın addımları: forma, əlaqə, VÖEN, hesab, SMS; hər biri bir dəfə', (tester) async {
    SharedPreferences.setMockInitialValues({StorageKeys.locale: 'az'});
    FlutterSecureStorage.setMockInitialValues({});
    await sl.reset();
    await configureDependencies(useMocks: true);
    await sl.unregister<AppEvents>();
    sl.registerSingleton<AppEvents>(AppEvents(server, sl(), os: 'android', version: () async => '1.0.2'));

    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        locale: const Locale('az'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          initialLocation: AppRoutes.register,
          routes: [
            GoRoute(path: AppRoutes.register, builder: (_, _) => const RegisterPage()),
            GoRoute(
              path: AppRoutes.verification,
              builder: (_, state) => VerificationPage(ticket: state.extra! as RegistrationTicket),
            ),
          ],
        ),
      ),
    );
    await _settle(tester, 2);
    expect(server.steps, ['open']);

    // Ad, VÖEN, şirkət (yalnız oxunur), e-poçt, telefon, şifrə.
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Əli Məmmədov');
    await tester.enterText(fields.at(3), 'yeni@sirket.az');
    await tester.enterText(fields.at(4), '501234567');
    await _settle(tester, 2);
    expect(server.steps, ['open', 'contacts']);

    await tester.enterText(fields.at(1), '1402715001');
    await _settle(tester);
    expect(server.steps, ['open', 'contacts', 'voen']);

    await tester.enterText(fields.at(5), 'sirr-12345');
    await tester.enterText(fields.at(4), '501234568');
    await tester.tap(find.text('Qeydiyyatdan Keç'));
    await _settle(tester);
    expect(find.byType(VerificationPage), findsOneWidget);
    expect(server.steps, ['open', 'contacts', 'voen', 'account']);

    await tester.enterText(find.descendant(of: find.byType(OtpInput), matching: find.byType(TextField)), '123456');
    await _settle(tester);
    expect(server.steps, ['open', 'contacts', 'voen', 'account', 'sms']);
    expect(server.bodies, isEmpty, reason: 'hadisələr başlamayıb');
    expect(tester.takeException(), isNull);
  });
}
