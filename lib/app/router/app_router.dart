import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/user.dart';
import '../../features/auth/presentation/bloc/auth/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/verification_page.dart';
import '../../features/categories/presentation/pages/categories_page.dart';
import '../../features/faq/presentation/pages/faq_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/profile/presentation/pages/profile_edit_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/subscription/domain/entities/payment.dart';
import '../../features/subscription/presentation/pages/checkout_page.dart';
import '../../features/subscription/presentation/pages/payment_page.dart';
import '../../features/subscription/presentation/pages/payments_page.dart';
import '../../features/subscription/presentation/pages/pricing_page.dart';
import '../../features/subscription/presentation/payment_args.dart';
import '../../features/tenders/presentation/pages/saved_page.dart';
import '../../features/tenders/presentation/pages/tender_detail_page.dart';
import '../../features/tenders/presentation/pages/tender_list_page.dart';
import '../shell/main_shell.dart';
import 'app_routes.dart';
import 'router_refresh.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Sessiya vəziyyətinə görə yönləndirən router.
GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: RouterRefreshStream(authBloc.stream.map((s) => s.status).distinct()),
    redirect: (context, state) {
      final status = authBloc.state.status;
      final location = state.matchedLocation;

      // Sessiya hələ bərpa olunmayıb — splash gözləyir.
      if (status == AuthStatus.unknown) return location == AppRoutes.splash ? null : AppRoutes.splash;
      if (location == AppRoutes.splash) return null;

      final authenticated = status == AuthStatus.authenticated;
      if (!authenticated && !AppRoutes.public.contains(location)) return AppRoutes.login;
      if (authenticated &&
          (location == AppRoutes.login || location == AppRoutes.register || location == AppRoutes.onboarding)) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.home),
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(path: AppRoutes.onboarding, builder: (_, _) => const OnboardingPage()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginPage()),
      GoRoute(path: AppRoutes.register, builder: (_, _) => const RegisterPage()),
      GoRoute(
        path: AppRoutes.verification,
        redirect: (_, state) => state.extra is RegistrationTicket ? null : AppRoutes.register,
        builder: (_, state) => VerificationPage(ticket: state.extra! as RegistrationTicket),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage())]),
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.tenders, builder: (_, _) => const TenderListPage())]),
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.notifications, builder: (_, _) => const NotificationsPage())],
          ),
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.saved, builder: (_, _) => const SavedPage())]),
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.profile, builder: (_, _) => const ProfilePage())]),
        ],
      ),
      GoRoute(
        path: AppRoutes.tenderDetail,
        builder: (_, state) => TenderDetailPage(id: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.categories, builder: (_, _) => const CategoriesPage()),
      GoRoute(
        path: AppRoutes.pricing,
        builder: (_, state) => PricingPage(fromRegistration: state.uri.queryParameters['flow'] == 'register'),
      ),
      GoRoute(
        path: AppRoutes.payment,
        redirect: (_, state) => state.extra is PaymentArgs ? null : AppRoutes.pricing,
        builder: (_, state) => PaymentPage(args: state.extra! as PaymentArgs),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        redirect: (_, state) => state.extra is PaymentOrder ? null : AppRoutes.pricing,
        builder: (_, state) => CheckoutPage(order: state.extra! as PaymentOrder),
      ),
      GoRoute(path: AppRoutes.payments, builder: (_, _) => const PaymentsPage()),
      GoRoute(
        path: AppRoutes.profileEdit,
        redirect: (_, state) => state.extra is User ? null : AppRoutes.profile,
        builder: (_, state) => ProfileEditPage(user: state.extra! as User),
      ),
      GoRoute(path: AppRoutes.faq, builder: (_, _) => const FaqPage()),
    ],
  );
}
