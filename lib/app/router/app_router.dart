import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/user.dart';
import '../../features/auth/presentation/bloc/auth/auth_bloc.dart';
import '../../features/auth/presentation/pages/account_closed_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/restore_account_page.dart';
import '../../features/auth/presentation/pages/verification_page.dart';
import '../../features/categories/presentation/pages/categories_page.dart';
import '../../features/contacts/presentation/pages/contacts_page.dart';
import '../../features/faq/presentation/pages/faq_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/intel/domain/entities/past_tender.dart';
import '../../features/intel/presentation/pages/analytics_page.dart';
import '../../features/intel/presentation/pages/buyer_page.dart';
import '../../features/intel/presentation/pages/buyers_page.dart';
import '../../features/intel/presentation/pages/competitor_page.dart';
import '../../features/intel/presentation/pages/competitors_page.dart';
import '../../features/intel/presentation/pages/past_tenders_page.dart';
import '../../features/market/domain/entities/contract.dart';
import '../../features/market/domain/entities/purchase_plan.dart';
import '../../features/market/presentation/pages/contracts_page.dart';
import '../../features/market/presentation/pages/plans_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/notifications/presentation/pages/push_settings_page.dart';
import '../../features/onboarding/presentation/pages/language_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/profile/presentation/pages/delete_account_page.dart';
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

      // Hesab indicə silinib: giriş ekranı yalnız "Hesabınız bağlandı" oxunandan sonra açılır.
      if (status == AuthStatus.closed) return location == AppRoutes.accountClosed ? null : AppRoutes.accountClosed;

      final authenticated = status == AuthStatus.authenticated;
      if (!authenticated && !AppRoutes.public.contains(location)) return AppRoutes.login;
      if (authenticated &&
          (location == AppRoutes.login ||
              location == AppRoutes.register ||
              location == AppRoutes.language ||
              location == AppRoutes.onboarding)) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.home),
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(path: AppRoutes.language, builder: (_, _) => const LanguagePage()),
      GoRoute(path: AppRoutes.onboarding, builder: (_, _) => const OnboardingPage()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginPage()),
      GoRoute(path: AppRoutes.register, builder: (_, _) => const RegisterPage()),
      GoRoute(
        path: AppRoutes.verification,
        redirect: (_, state) => state.extra is RegistrationTicket ? null : AppRoutes.register,
        builder: (_, state) => VerificationPage(ticket: state.extra! as RegistrationTicket),
      ),
      GoRoute(
        path: AppRoutes.restoreAccount,
        redirect: (_, state) => state.extra is PendingDeletion ? null : AppRoutes.login,
        builder: (_, state) => RestoreAccountPage(pending: state.extra! as PendingDeletion),
      ),
      GoRoute(path: AppRoutes.accountClosed, builder: (_, _) => const AccountClosedPage()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(shell: shell),
        // Sırası `ShellTab` ilə eynidir.
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage())]),
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.tenders, builder: (_, _) => const TenderListPage())]),
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.analytics, builder: (_, _) => const AnalyticsPage())]),
          StatefulShellBranch(
            routes: [
              GoRoute(path: AppRoutes.notificationsTab, builder: (_, _) => const NotificationsPage(isTab: true)),
            ],
          ),
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.saved, builder: (_, _) => const SavedPage())]),
          StatefulShellBranch(routes: [GoRoute(path: AppRoutes.profile, builder: (_, _) => const ProfilePage())]),
        ],
      ),
      GoRoute(path: AppRoutes.notifications, builder: (_, _) => const NotificationsPage()),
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
      GoRoute(path: AppRoutes.deleteAccount, builder: (_, _) => const DeleteAccountPage()),
      GoRoute(path: AppRoutes.faq, builder: (_, _) => const FaqPage()),
      GoRoute(path: AppRoutes.pushSettings, builder: (_, _) => const PushSettingsPage()),
      GoRoute(
        path: AppRoutes.pastTenders,
        builder: (_, state) => switch (state.extra) {
          final PastTenderFilter filter => PastTendersPage(filter: filter),
          _ => const PastTendersPage(),
        },
      ),
      GoRoute(path: AppRoutes.competitors, builder: (_, _) => const CompetitorsPage()),
      GoRoute(
        path: AppRoutes.competitorProfile,
        builder: (_, state) => CompetitorPage(companyKey: state.uri.queryParameters['key'] ?? ''),
      ),
      GoRoute(path: AppRoutes.buyers, builder: (_, _) => const BuyersPage()),
      GoRoute(
        path: AppRoutes.buyerProfile,
        builder: (_, state) => BuyerPage(buyerKey: state.uri.queryParameters['key'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.plans,
        builder: (_, state) => switch (state.extra) {
          final PlanFilter filter => PlansPage(filter: filter),
          _ => const PlansPage(),
        },
      ),
      GoRoute(
        path: AppRoutes.contracts,
        builder: (_, state) => switch (state.extra) {
          final ContractFilter filter => ContractsPage(filter: filter),
          _ => const ContractsPage(),
        },
      ),
      GoRoute(path: AppRoutes.contacts, builder: (_, _) => const ContactsDirectoryPage()),
    ],
  );
}
