abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const verification = '/verification';

  // Alt menyunun 5 bölməsi.
  static const home = '/home';
  static const tenders = '/tenders';
  static const notifications = '/notifications';
  static const saved = '/saved';
  static const profile = '/profile';

  static const tenderDetail = '/tender/:id';
  static const categories = '/categories';
  static const pricing = '/pricing';
  static const payment = '/payment';
  static const checkout = '/checkout';
  static const payments = '/payments';
  static const profileEdit = '/profile-edit';
  static const faq = '/faq';

  static String tender(String id) => '/tender/$id';

  /// Qeydiyyatın 3-cü addımı kimi açılan paket seçimi.
  static const pricingFromRegistration = '$pricing?flow=register';

  /// Sessiya olmadan açıla bilən ekranlar.
  static const public = {splash, onboarding, login, register, verification};
}
