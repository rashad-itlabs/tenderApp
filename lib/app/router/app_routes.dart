abstract final class AppRoutes {
  static const splash = '/splash';
  static const language = '/language';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const verification = '/verification';

  /// Silinmiş hesaba giriş: "Bərpa et".
  static const restoreAccount = '/account/restore';

  /// Hesab indicə silindi. Yalnız router açır ([AuthStatus.closed]).
  static const accountClosed = '/account/closed';

  // Alt menyunun bölmələri: üçüncü yerdə analitika, o bağlıdırsa, bildirişlər durur.
  static const home = '/home';
  static const tenders = '/tenders';
  static const analytics = '/intel/analytics';
  static const notificationsTab = '/notifications-tab';
  static const saved = '/saved';
  static const profile = '/profile';

  /// Ana səhifədəki zəngdən, alt menyusuz.
  static const notifications = '/notifications';
  static const tenderDetail = '/tender/:id';
  static const categories = '/categories';
  static const pricing = '/pricing';
  static const payment = '/payment';
  static const checkout = '/checkout';
  static const payments = '/payments';
  static const profileEdit = '/profile-edit';
  static const deleteAccount = '/account/delete';
  static const faq = '/faq';

  /// Push bildirişlərinin növləri: hansının telefona gəlməsi.
  static const pushSettings = '/push-settings';

  // Kəşfiyyat.
  static const pastTenders = '/intel/past-tenders';
  static const competitors = '/intel/competitors';
  static const competitorProfile = '/intel/competitors/profile';
  static const buyers = '/intel/buyers';
  static const buyerProfile = '/intel/buyers/profile';

  // Satınalma planları və müqavilələr: filtr `extra` ilə verilir.
  static const plans = '/purchase-plans';
  static const contracts = '/contracts';

  /// Satınalmaya cavabdeh şəxslər.
  static const contacts = '/contacts';

  static String tender(String id) => '/tender/$id';

  static String competitor(String key) => _withKey(competitorProfile, key);

  static String buyer(String key) => _withKey(buyerProfile, key);

  static String _withKey(String path, String key) => Uri(path: path, queryParameters: {'key': key}).toString();

  /// Qeydiyyatın 3-cü addımı kimi açılan paket seçimi.
  static const pricingFromRegistration = '$pricing?flow=register';

  /// Sessiya olmadan açıla bilən ekranlar.
  static const public = {splash, language, onboarding, login, register, verification, restoreAccount};
}
