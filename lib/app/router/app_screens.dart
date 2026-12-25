import 'package:go_router/go_router.dart';

import '../../core/analytics/app_events.dart';
import 'app_routes.dart';

/// Marşrutun şablonu → tətbiqin hadisələrindəki ekran. Burada olmayan marşrut (splash və
/// hesabın silinməsi, `/account/…`) hadisə yazmır; yeni ekran bura da əlavə olunur (test bunu
/// yoxlayır).
const routeScreens = <String, AppScreen>{
  AppRoutes.language: AppScreen.language,
  AppRoutes.onboarding: AppScreen.onboarding,
  AppRoutes.login: AppScreen.login,
  AppRoutes.register: AppScreen.register,
  AppRoutes.verification: AppScreen.verification,
  AppRoutes.home: AppScreen.home,
  AppRoutes.tenders: AppScreen.tenders,
  AppRoutes.analytics: AppScreen.analytics,
  AppRoutes.notificationsTab: AppScreen.notifications,
  AppRoutes.saved: AppScreen.saved,
  AppRoutes.profile: AppScreen.profile,
  AppRoutes.notifications: AppScreen.notifications,
  AppRoutes.tenderDetail: AppScreen.tender,
  AppRoutes.categories: AppScreen.categories,
  AppRoutes.pricing: AppScreen.pricing,
  AppRoutes.payment: AppScreen.payment,
  AppRoutes.checkout: AppScreen.checkout,
  AppRoutes.payments: AppScreen.payments,
  AppRoutes.profileEdit: AppScreen.profileEdit,
  AppRoutes.faq: AppScreen.faq,
  AppRoutes.pushSettings: AppScreen.pushSettings,
  AppRoutes.pastTenders: AppScreen.pastTenders,
  AppRoutes.competitors: AppScreen.competitors,
  AppRoutes.competitorProfile: AppScreen.competitor,
  AppRoutes.buyers: AppScreen.buyers,
  AppRoutes.buyerProfile: AppScreen.buyer,
  AppRoutes.plans: AppScreen.plans,
  AppRoutes.contracts: AppScreen.contracts,
  AppRoutes.contacts: AppScreen.contacts,
};

/// Ən üstdəki ekran: `push` ilə açılan və alt menyunun bölməsi də.
AppScreen? screenOf(GoRouter router) {
  final config = router.routerDelegate.currentConfiguration;
  if (config.matches.isEmpty) return null;
  return routeScreens[config.last.route.path];
}
