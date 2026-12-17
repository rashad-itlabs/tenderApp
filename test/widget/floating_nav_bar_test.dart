import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/l10n/generated/app_localizations.dart';
import 'package:tender/core/theme/app_theme.dart';
import 'package:tender/core/widgets/floating_nav_bar.dart';

void main() {
  // Eni ölçmək üçün real şriftlər lazımdır.
  setUpAll(() async {
    for (final family in ['PlusJakartaSans', 'Manrope']) {
      final loader = FontLoader(family);
      for (final w in [400, 500, 600, 700, 800]) {
        loader.addFont(rootBundle.load('assets/fonts/$family-$w.ttf'));
      }
      await loader.load();
    }
  });

  Future<void> pump(WidgetTester tester, List<String> labels, int active, {double textScale = 1}) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: Scaffold(
          bottomNavigationBar: FloatingNavBar(
            currentIndex: active,
            onTap: (_) {},
            items: [for (final l in labels) NavItem(icon: Icons.circle, activeIcon: Icons.circle, label: l)],
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  for (final code in ['az', 'ru', 'en']) {
    for (final width in [360.0, 375.0, 390.0, 412.0]) {
      testWidgets('$code, ${width.toInt()} px: hər bölmənin adı tam sığır', (tester) async {
        tester.view
          ..physicalSize = Size(width, 800)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final l10n = lookupAppLocalizations(Locale(code));
        for (final third in [l10n.navAnalytics, l10n.navNotifications]) {
          final labels = [l10n.navHome, l10n.navTenders, third, l10n.navSaved, l10n.navProfile];
          for (final (i, label) in labels.indexed) {
            await pump(tester, labels, i);
            expect(tester.takeException(), isNull, reason: label);
            final text = tester.renderObject<RenderParagraph>(find.text(label));
            expect(text.didExceedMaxLines, isFalse, reason: label);
            expect(text.size.width, greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity)), reason: label);
          }
        }
      });
    }
  }

  testWidgets('böyük şriftdə ad qısalır, menyu kənara çıxmır', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const labels = ['Ana səhifə', 'Tenderlər', 'Analitika', 'Seçilmişlər', 'Kabinet'];
    for (var i = 0; i < labels.length; i++) {
      await pump(tester, labels, i, textScale: 2);
      expect(tester.takeException(), isNull, reason: labels[i]);
    }
  });
}
