import 'dart:ui';

import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/analytics/app_events.dart';
import '../../core/config/api_config.dart';
import '../../core/network/api_client.dart';
import '../../core/network/server_language.dart';
import '../../core/network/token_store.dart';
import '../../core/storage/local_storage.dart';
import '../../features/account/data/account_api.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/services/auth_service.dart';
import '../../features/auth/data/services/mock_auth_service.dart';
import '../../features/auth/data/services/remote_auth_service.dart';
import '../../features/auth/domain/entities/user.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth/auth_bloc.dart';
import '../../features/auth/presentation/bloc/login/login_bloc.dart';
import '../../features/auth/presentation/bloc/register/register_bloc.dart';
import '../../features/auth/presentation/bloc/restore/restore_bloc.dart';
import '../../features/auth/presentation/bloc/verification/verification_bloc.dart';
import '../../features/categories/data/repositories/category_repository_impl.dart';
import '../../features/categories/data/services/category_service.dart';
import '../../features/categories/data/services/mock_category_service.dart';
import '../../features/categories/data/services/remote_category_service.dart';
import '../../features/categories/domain/repositories/category_repository.dart';
import '../../features/categories/presentation/bloc/categories_bloc.dart';
import '../../features/contacts/data/repositories/contacts_repository_impl.dart';
import '../../features/contacts/data/services/contacts_service.dart';
import '../../features/contacts/data/services/mock_contacts_service.dart';
import '../../features/contacts/data/services/remote_contacts_service.dart';
import '../../features/contacts/domain/entities/contacts_directory.dart';
import '../../features/contacts/domain/repositories/contacts_repository.dart';
import '../../features/contacts/presentation/bloc/contacts_blocs.dart';
import '../../features/contacts/presentation/bloc/opens/contact_opens_bloc.dart';
import '../../features/faq/data/repositories/faq_repository_impl.dart';
import '../../features/faq/data/services/faq_service.dart';
import '../../features/faq/data/services/local_faq_service.dart';
import '../../features/faq/domain/repositories/faq_repository.dart';
import '../../features/faq/presentation/bloc/faq_bloc.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/intel/data/repositories/intel_repository_impl.dart';
import '../../features/intel/data/services/intel_service.dart';
import '../../features/intel/data/services/mock_intel_service.dart';
import '../../features/intel/data/services/remote_intel_service.dart';
import '../../features/intel/domain/entities/company.dart';
import '../../features/intel/domain/entities/intel.dart';
import '../../features/intel/domain/entities/past_tender.dart';
import '../../features/intel/domain/repositories/intel_repository.dart';
import '../../features/intel/presentation/bloc/availability/intel_availability_bloc.dart';
import '../../features/intel/presentation/bloc/follows/follows_bloc.dart';
import '../../features/market/data/repositories/market_repository_impl.dart';
import '../../features/market/data/services/market_service.dart';
import '../../features/market/data/services/mock_market_service.dart';
import '../../features/market/data/services/remote_market_service.dart';
import '../../features/market/domain/entities/contract.dart';
import '../../features/market/domain/entities/purchase_plan.dart';
import '../../features/market/domain/repositories/market_repository.dart';
import '../../features/market/presentation/bloc/contract_prefs/contract_prefs_bloc.dart';
import '../../features/market/presentation/bloc/market_blocs.dart';
import '../../features/market/presentation/bloc/plan_follows/plan_follows_bloc.dart';
import '../../features/notifications/data/push/push_messaging.dart';
import '../../features/notifications/data/push/push_service.dart';
import '../../features/notifications/data/push_api.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/data/services/app_notification_service.dart';
import '../../features/notifications/data/services/feed_notification_service.dart';
import '../../features/notifications/data/services/mock_notification_service.dart';
import '../../features/notifications/data/services/notification_service.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../features/notifications/presentation/bloc/push_kinds/push_kinds_bloc.dart';
import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/presentation/bloc/onboarding_bloc.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/data/services/mock_profile_service.dart';
import '../../features/profile/data/services/profile_service.dart';
import '../../features/profile/data/services/remote_profile_service.dart';
import '../../features/profile/domain/entities/contact_code.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/presentation/bloc/edit/profile_edit_bloc.dart';
import '../../features/profile/presentation/bloc/contact_code/contact_code_bloc.dart';
import '../../features/profile/presentation/bloc/deletion/account_deletion_bloc.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/splash/presentation/bloc/splash_bloc.dart';
import '../../features/subscription/data/repositories/subscription_repository_impl.dart';
import '../../features/subscription/data/services/mock_subscription_service.dart';
import '../../features/subscription/data/services/remote_subscription_service.dart';
import '../../features/subscription/data/services/subscription_service.dart';
import '../../features/subscription/domain/repositories/subscription_repository.dart';
import '../../features/subscription/presentation/bloc/payment/payment_bloc.dart';
import '../../features/subscription/presentation/bloc/payments/payments_bloc.dart';
import '../../features/subscription/presentation/bloc/pricing/pricing_bloc.dart';
import '../../features/subscription/presentation/payment_args.dart';
import '../../features/tenders/data/repositories/tender_repository_impl.dart';
import '../../features/tenders/data/services/mock_tender_service.dart';
import '../../features/tenders/data/services/remote_tender_service.dart';
import '../../features/tenders/data/services/tender_service.dart';
import '../../features/tenders/domain/entities/tender_filter.dart';
import '../../features/tenders/domain/repositories/tender_repository.dart';
import '../../features/tenders/presentation/bloc/saved/saved_tenders_bloc.dart';
import '../../features/tenders/presentation/bloc/tender_detail/tender_detail_bloc.dart';
import '../../features/tenders/presentation/bloc/tender_filter/tender_filter_bloc.dart';
import '../../features/tenders/presentation/bloc/tender_list/tender_list_bloc.dart';

/// Service locator.
final sl = GetIt.instance;

/// Tətbiqin hadisələri; asılılıqlar qeydə alınmayıbsa (vidcet testləri), `null`.
AppEvents? get appEvents => sl.isRegistered<AppEvents>() ? sl<AppEvents>() : null;

/// Asılılıqların qeydiyyatı.
///
/// Servislər tender.az API-si ilə işləyir (`Remote…Service`, Dio). [useMocks] `true`
/// olduqda onların yerinə `Mock…Service` qeydiyyatdan keçir: testlər və serversiz
/// nümayiş üçün (`--dart-define=USE_MOCKS=true`).
Future<void> configureDependencies({bool useMocks = ApiConfig.useMocks}) async {
  final prefs = await SharedPreferences.getInstance();

  sl
    ..registerSingleton<LocalStorage>(LocalStorage(prefs))
    ..registerSingleton<TokenStore>(TokenStore());

  useMocks ? _registerMockServices() : _registerRemoteServices();

  sl
    // Serverdə API-si olmayan məzmun
    ..registerLazySingleton<FaqService>(() => const LocalFaqService())

    // Repositories
    ..registerLazySingleton<SettingsRepository>(() => SettingsRepositoryImpl(sl()))
    ..registerLazySingleton<OnboardingRepository>(() => OnboardingRepositoryImpl(sl()))
    // Çıxışdan əvvəl, sessiya hələ açıq ikən: bu telefon daha push almasın.
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl(), sl(), sl(), beforeLogout: () => sl<PushService>().stop()),
    )
    ..registerLazySingleton<TenderRepository>(() => TenderRepositoryImpl(sl()))
    ..registerLazySingleton<CategoryRepository>(() => CategoryRepositoryImpl(sl()))
    ..registerLazySingleton<NotificationRepository>(() => NotificationRepositoryImpl(sl()))
    ..registerLazySingleton<SubscriptionRepository>(() => SubscriptionRepositoryImpl(sl()))
    ..registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl(sl(), sl()))
    ..registerLazySingleton<FaqRepository>(() => FaqRepositoryImpl(sl()))
    ..registerLazySingleton<IntelRepository>(() => IntelRepositoryImpl(sl(), sl()))
    ..registerLazySingleton<MarketRepository>(() => MarketRepositoryImpl(sl()))
    ..registerLazySingleton<ContactsRepository>(() => ContactsRepositoryImpl(sl()))

    // Tətbiq səviyyəli bloc-lar (bütün ekranlar üçün ortaq)
    ..registerLazySingleton<SettingsBloc>(() => SettingsBloc(sl()))
    ..registerLazySingleton<AuthBloc>(() => AuthBloc(sl()))
    ..registerLazySingleton<SavedTendersBloc>(() => SavedTendersBloc(sl(), accessChanges: _accessChanges))
    ..registerLazySingleton<NotificationsBloc>(() => NotificationsBloc(sl(), accessChanges: _accessChanges))
    ..registerLazySingleton<FollowsBloc>(() => FollowsBloc(sl(), accessChanges: _accessChanges))
    ..registerLazySingleton<IntelAvailabilityBloc>(() => IntelAvailabilityBloc(sl(), accessChanges: _accessChanges))

    // Ekran bloc-ları (hər açılışda yenisi)
    ..registerFactory<SplashBloc>(() => SplashBloc(sl(), sl(), sl()))
    ..registerFactory<OnboardingBloc>(() => OnboardingBloc(sl()))
    ..registerFactory<LoginBloc>(() => LoginBloc(sl()))
    ..registerFactory<RegisterBloc>(() => RegisterBloc(sl()))
    ..registerFactory<RestoreBloc>(() => RestoreBloc(sl()))
    ..registerFactoryParam<VerificationBloc, RegistrationTicket, void>(
      (ticket, _) => VerificationBloc(sl(), ticket),
    )
    ..registerFactory<HomeBloc>(() => HomeBloc(sl(), sl(), sl()))
    ..registerFactory<TenderListBloc>(() => TenderListBloc(sl(), accessChanges: _accessChanges))
    ..registerFactoryParam<TenderFilterBloc, TenderFilter, void>(
      (filter, _) => TenderFilterBloc(sl(), sl(), filter),
    )
    ..registerFactoryParam<TenderDetailBloc, String, void>((id, _) => TenderDetailBloc(sl(), id))
    ..registerFactory<CategoriesBloc>(() => CategoriesBloc(sl(), sl()))
    ..registerFactory<PricingBloc>(() => PricingBloc(sl()))
    ..registerFactoryParam<PaymentBloc, PaymentArgs, void>((args, _) => PaymentBloc(sl(), sl(), args))
    ..registerFactory<PaymentsBloc>(() => PaymentsBloc(sl()))
    ..registerFactory<ProfileBloc>(() => ProfileBloc(sl(), sl(), sl()))
    ..registerFactoryParam<ProfileEditBloc, User, void>((user, _) => ProfileEditBloc(sl(), user))
    ..registerFactoryParam<ContactCodeBloc, ContactCode, void>((sent, _) => ContactCodeBloc(sl(), sent))
    ..registerFactory<AccountDeletionBloc>(() => AccountDeletionBloc(sl()))
    ..registerFactory<FaqBloc>(() => FaqBloc(sl()))
    ..registerFactory<PushKindsBloc>(() => PushKindsBloc(sl()))

    // Kəşfiyyat
    ..registerFactoryParam<PastTendersBloc, PastTenderFilter, void>(
      (filter, _) => IntelListBloc(sl<IntelRepository>().getPastTenders, filter, accessChanges: _accessChanges),
    )
    ..registerFactoryParam<CompetitorsBloc, CompanyFilter<CompetitorSort>, void>(
      (filter, _) => IntelListBloc(sl<IntelRepository>().getCompetitors, filter, accessChanges: _accessChanges),
    )
    ..registerFactoryParam<BuyersBloc, CompanyFilter<BuyerSort>, void>(
      (filter, _) => IntelListBloc(sl<IntelRepository>().getBuyers, filter, accessChanges: _accessChanges),
    )
    ..registerFactoryParam<CompetitorBloc, CompanyQuery, void>(
      (query, _) => IntelDetailBloc(sl<IntelRepository>().getCompetitor, query, accessChanges: _accessChanges),
    )
    ..registerFactoryParam<BuyerBloc, CompanyQuery, void>(
      (query, _) => IntelDetailBloc(sl<IntelRepository>().getBuyer, query, accessChanges: _accessChanges),
    )
    ..registerFactoryParam<AnalyticsBloc, AnalyticsQuery, void>(
      (query, _) => IntelDetailBloc(sl<IntelRepository>().getAnalytics, query, accessChanges: _accessChanges),
    )

    // Satınalma planları və müqavilələr
    ..registerFactoryParam<PlansBloc, PlanFilter, void>(
      (filter, _) => IntelListBloc(sl<MarketRepository>().getPlans, filter, accessChanges: _accessChanges),
    )
    ..registerFactory<PlanFollowsBloc>(() => PlanFollowsBloc(sl()))
    ..registerFactoryParam<PurchaseHistoryBloc, int, void>(
      (planId, _) => IntelDetailBloc(sl<MarketRepository>().getPurchaseHistory, planId, accessChanges: _accessChanges),
    )
    ..registerFactoryParam<ContractsBloc, ContractFilter, void>(
      (filter, _) => IntelListBloc(sl<MarketRepository>().getContracts, filter, accessChanges: _accessChanges),
    )
    ..registerFactory<ContractPrefsBloc>(() => ContractPrefsBloc(sl()))

    // Əlaqələr
    ..registerFactoryParam<ContactsBloc, ContactsFilter, void>(
      (filter, _) => IntelListBloc(sl<ContactsRepository>().getContacts, filter, accessChanges: _accessChanges),
    )
    ..registerFactory<ContactOpensBloc>(() => ContactOpensBloc(sl()));
}

/// Paket alınanda bağlı bölmələr yenidən yüklənir.
Stream<void> get _accessChanges => sl<SubscriptionRepository>().changes;

/// Tətbiqin indiki dili: ayarlarda seçilən, seçilməyibsə — telefonun dili.
String _languageCode() =>
    sl<SettingsRepository>().languageCode ??
    SupportedLanguages.resolve([for (final locale in PlatformDispatcher.instance.locales) locale.languageCode]);

void _registerRemoteServices() {
  sl
    ..registerLazySingleton<ApiClient>(() => ApiClient.create(sl()))
    ..registerLazySingleton<ServerLanguage>(() => const ServerLanguage(_languageCode))
    ..registerLazySingleton<AccountApi>(() => AccountApi(sl(), sl()))
    ..registerLazySingleton<AuthService>(() => RemoteAuthService(sl(), sl()))
    ..registerLazySingleton<TenderService>(() => RemoteTenderService(sl()))
    ..registerLazySingleton<CategoryService>(() => RemoteCategoryService(sl()))
    ..registerLazySingleton<PushApi>(() => PushApi(sl()))
    ..registerLazySingleton<PushService>(
      () => FirebasePushService(
        FirebasePushMessaging(),
        sl(),
        onPermission: (granted) => sl<AppEvents>().pushAnswer(granted: granted),
      ),
    )
    ..registerLazySingleton<AppEvents>(() => AppEvents(RemoteAppEventsApi(sl()), sl()))
    ..registerLazySingleton<NotificationService>(
      () => AppNotificationService(sl(), FeedNotificationService(sl(), sl(), sl())),
    )
    ..registerLazySingleton<SubscriptionService>(() => RemoteSubscriptionService(sl(), sl()))
    ..registerLazySingleton<ProfileService>(() => RemoteProfileService(sl()))
    ..registerLazySingleton<IntelService>(() => RemoteIntelService(sl(), sl()))
    ..registerLazySingleton<MarketService>(() => RemoteMarketService(sl()))
    ..registerLazySingleton<ContactsService>(() => RemoteContactsService(sl()));
}

void _registerMockServices() {
  sl
    ..registerLazySingleton<AuthService>(() => MockAuthService(sl()))
    ..registerLazySingleton<TenderService>(() => MockTenderService(sl()))
    ..registerLazySingleton<CategoryService>(() => MockCategoryService(sl(), sl()))
    ..registerLazySingleton<PushService>(() => const NoPushService())
    ..registerLazySingleton<AppEvents>(() => AppEvents(const SilentAppEventsApi(), sl()))
    ..registerLazySingleton<NotificationService>(MockNotificationService.new)
    ..registerLazySingleton<SubscriptionService>(() => MockSubscriptionService(sl()))
    ..registerLazySingleton<ProfileService>(MockProfileService.new)
    ..registerLazySingleton<IntelService>(MockIntelService.new)
    ..registerLazySingleton<MarketService>(MockMarketService.new)
    ..registerLazySingleton<ContactsService>(MockContactsService.new);
}
