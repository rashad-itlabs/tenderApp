import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tender/app/router/app_routes.dart';
import 'package:tender/core/l10n/generated/app_localizations.dart';
import 'package:tender/core/theme/app_theme.dart';
import 'package:tender/features/tenders/domain/entities/tender_contacts.dart';
import 'package:tender/features/tenders/presentation/widgets/contacts_cards.dart';

Future<void> _pump(WidgetTester tester, Widget card) => tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        locale: const Locale('az'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(routes: [
          GoRoute(path: '/', builder: (_, _) => Scaffold(body: card)),
          GoRoute(path: AppRoutes.pricing, builder: (_, _) => const Text('tariflər')),
        ]),
      ),
    );

void main() {
  testWidgets('say, limit və düymə', (tester) async {
    var presses = 0;
    await _pump(
      tester,
      HiddenContactsCard(hidden: const HiddenContacts(people: 2, left: 49), loading: false, onOpen: () => presses++),
    );
    expect(find.text('2 nəfər satınalmaya cavabdehdir'), findsOneWidget);
    expect(find.textContaining('Bu gün daha 49 təşkilat aça bilərsiniz.'), findsOneWidget);
    await tester.tap(find.text('Əlaqələri aç'));
    expect(presses, 1);
  });

  testWidgets('bu gün açılmış təşkilat limiti azaltmır', (tester) async {
    await _pump(
      tester,
      HiddenContactsCard(hidden: const HiddenContacts(people: 2, left: 0, opened: true), loading: false, onOpen: () {}),
    );
    expect(find.text('Əlaqələrə bax'), findsOneWidget);
    expect(find.textContaining('təşkilat aça bilərsiniz'), findsNothing);
  });

  testWidgets('paket lazımdırsa, tariflərə keçid var', (tester) async {
    await _pump(tester, const ContactsRefusalCard(refusal: ContactsRefusal(message: 'Paketlə görəcəksiniz', needsPlan: true)));
    await tester.tap(find.text('Paket seç'));
    await tester.pumpAndSettle();
    expect(find.text('tariflər'), findsOneWidget);
  });

  testWidgets('limit bitibsə, düymə yoxdur', (tester) async {
    await _pump(tester, const ContactsRefusalCard(refusal: ContactsRefusal(message: 'Bu gün 50 təşkilat açmısınız', note: 'Sabah')));
    expect(find.text('Bu gün 50 təşkilat açmısınız'), findsOneWidget);
    expect(find.text('Paket seç'), findsNothing);
  });

  testWidgets('açılmış şəxs: daxili nömrə göstərilir, zəng əsas nömrəyə gedir', (tester) async {
    final links = <String>[];
    await _pump(
      tester,
      ContactsCard(
        onOpen: links.add,
        contacts: const [
          TenderContact(name: 'Aygün', phone: '+994125550101', phoneLabel: '+994 12 555 01 01', phoneExt: '105'),
          TenderContact(name: 'Elçin', phoneNote: '555-01-0X'),
        ],
      ),
    );
    expect(find.text('+994 12 555 01 01, daxili 105'), findsOneWidget);
    expect(find.text('555-01-0X'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.call_outlined));
    expect(links, ['tel:+994125550101']);
  });
}
