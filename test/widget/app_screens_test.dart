import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tender/app/router/app_router.dart';
import 'package:tender/app/router/app_routes.dart';
import 'package:tender/app/router/app_screens.dart';
import 'package:tender/core/analytics/app_events.dart';
import 'package:tender/features/auth/presentation/bloc/auth/auth_bloc.dart';

import '../helpers/fakes.dart';

void main() {
  test('tətbiqin hər marşrutunun hadisələrdə ekranı var (splash və hesabın silinməsindən başqa)', () {
    final router = createRouter(AuthBloc(FakeAuthRepository()));
    final paths = <String>[];
    void collect(List<RouteBase> routes) {
      for (final route in routes) {
        if (route is GoRoute) paths.add(route.path);
        collect(route.routes);
      }
    }

    collect(router.configuration.routes);
    bool silent(String p) => p == '/' || p == AppRoutes.splash || p.startsWith('/account/');
    final missing = paths.where((p) => !silent(p) && !routeScreens.containsKey(p)).toList();
    expect(missing, isEmpty);
    expect(routeScreens.keys.where((p) => !paths.contains(p)), isEmpty, reason: 'köhnə marşrut qalıb');
    router.dispose();
  });

  testWidgets('ekran: go, alt menyunun bölmələri, push və geri', (tester) async {
    late StatefulNavigationShell shell;
    final router = GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, s) => shell = s,
          branches: [
            StatefulShellBranch(routes: [GoRoute(path: AppRoutes.home, builder: (_, _) => const Text('home'))]),
            StatefulShellBranch(routes: [GoRoute(path: AppRoutes.tenders, builder: (_, _) => const Text('list'))]),
          ],
        ),
        GoRoute(path: AppRoutes.tenderDetail, builder: (_, _) => const Text('tender')),
        GoRoute(path: AppRoutes.competitorProfile, builder: (_, _) => const Text('competitor')),
      ],
    );
    addTearDown(router.dispose);
    final seen = <AppScreen?>[];
    router.routerDelegate.addListener(() => seen.add(screenOf(router)));
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    expect(screenOf(router), AppScreen.home);

    shell.goBranch(1);
    await tester.pumpAndSettle();
    expect(seen.last, AppScreen.tenders);

    unawaited(router.push(AppRoutes.tender('900000101')));
    await tester.pumpAndSettle();
    expect(seen.last, AppScreen.tender);

    unawaited(router.push(AppRoutes.competitor('“Nümunə” MMC')));
    await tester.pumpAndSettle();
    expect(seen.last, AppScreen.competitor);

    router.pop();
    await tester.pumpAndSettle();
    expect(seen.last, AppScreen.tender);

    router.pop();
    await tester.pumpAndSettle();
    expect(seen.last, AppScreen.tenders);

    shell.goBranch(0);
    await tester.pumpAndSettle();
    expect(seen.last, AppScreen.home);
  });
}
