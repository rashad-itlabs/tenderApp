import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tender/app/di/injection.dart';
import 'package:tender/core/analytics/app_events.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/l10n/generated/app_localizations.dart';
import 'package:tender/core/storage/local_storage.dart';
import 'package:tender/core/theme/app_theme.dart';
import 'package:tender/core/utils/json_x.dart';
import 'package:tender/features/contacts/presentation/widgets/contacts_teaser.dart';
import 'package:tender/features/subscription/presentation/widgets/locked_view.dart';
import 'package:tender/features/tenders/domain/entities/tender_contacts.dart';
import 'package:tender/features/tenders/presentation/widgets/contacts_cards.dart';

class _Api implements AppEventsApi {
  final bodies = <Json>[];
  final steps = <String>[];
  final clicks = <Json>[];

  List<Json> get events => [for (final b in bodies) ...(b['events'] as List).cast<Json>()];

  @override
  Future<bool?> enabled() async => true;

  @override
  Future<bool> send(Json body) async {
    bodies.add(body);
    return true;
  }

  @override
  Future<void> registerStep(String step) async => steps.add(step);

  @override
  Future<void> clientEvent(Json body) async => clicks.add(body);
}

void main() {
  late _Api api;
  late AppEvents events;

  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({StorageKeys.appOpened: true});
    api = _Api();
    events = AppEvents(api, LocalStorage(await SharedPreferences.getInstance()), os: 'android', version: () async => '1.0.2');
    sl.registerSingleton<AppEvents>(events);
  });

  tearDown(() async {
    events.dispose();
    await sl.reset();
  });

  Future<List<Json>> shown(WidgetTester tester, Widget view) async {
    events
      ..start()
      ..screen(AppScreen.tender);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        locale: const Locale('az'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => Scaffold(body: view))]),
      ),
    );
    await tester.pump();
    // Eyni vidcet yenidən qurulanda ikinci hadisə yoxdur.
    await tester.pump();
    events.flush();
    return [for (final e in api.events) if (e['event'] != 'app_open' && e['event'] != 'app_screen') e];
  }

  testWidgets('"paketinizdə yoxdur": app_stop section', (tester) async {
    expect(await shown(tester, const LockedView()), [
      {'event': 'app_stop', 'what': 'section', 'ago': 0},
    ]);
  });

  testWidgets('paket tələb edən xəta da app_stop section, app_error deyil', (tester) async {
    final view = FailureView(failure: const Failure(FailureCode.subscriptionRequired, null, 403), onRetry: () {});
    expect([for (final e in await shown(tester, view)) e['event']], ['app_stop']);
  });

  testWidgets('yüklənmə xətası: app_error ekranla və serverin kodu ilə', (tester) async {
    final view = FailureView(failure: const Failure(FailureCode.server, null, 503), onRetry: () {});
    expect(await shown(tester, view), [
      {'event': 'app_error', 'screen': 'tender', 'code': 503, 'ago': 0},
    ]);
  });

  testWidgets('cavab gəlməyibsə, code = net; mətn dəyişə bilər', (tester) async {
    const view = LoadErrorView(failure: Failure(FailureCode.network), message: 'Tender tapılmadı');
    expect(await shown(tester, view), [
      {'event': 'app_error', 'screen': 'tender', 'code': 'net', 'ago': 0},
    ]);
    expect(find.text('Tender tapılmadı'), findsOneWidget);
  });

  testWidgets('əlaqələr: paket lazımdırsa contacts, günün həddi limit', (tester) async {
    const plan = ContactsRefusalCard(refusal: ContactsRefusal(message: 'Paketlə görəcəksiniz', needsPlan: true));
    expect([for (final e in await shown(tester, plan)) e['what']], ['contacts']);
  });

  testWidgets('əlaqələrin günlük həddi: limit', (tester) async {
    const limit = ContactsRefusalCard(refusal: ContactsRefusal(message: 'Bu gün 50 təşkilat açmısınız'));
    expect([for (final e in await shown(tester, limit)) e['what']], ['limit']);
  });

  testWidgets('paketsiz hesabda bulanıq əlaqələr: contacts', (tester) async {
    expect([for (final e in await shown(tester, const ContactsTeaser())) e['what']], ['contacts']);
  });
}
