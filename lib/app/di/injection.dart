import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/local_storage.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/services/auth_service.dart';
import '../../features/auth/data/services/mock_auth_service.dart';
import '../../features/auth/domain/entities/user.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth/auth_bloc.dart';
import '../../features/auth/presentation/bloc/login/login_bloc.dart';
import '../../features/auth/presentation/bloc/register/register_bloc.dart';
import '../../features/auth/presentation/bloc/verification/verification_bloc.dart';
import '../../features/categories/data/repositories/category_repository_impl.dart';
import '../../features/categories/data/services/category_service.dart';
import '../../features/categories/data/services/mock_category_service.dart';
import '../../features/categories/domain/repositories/category_repository.dart';
import '../../features/categories/presentation/bloc/categories_bloc.dart';
import '../../features/faq/data/repositories/faq_repository_impl.dart';
import '../../features/faq/data/services/faq_service.dart';
import '../../features/faq/data/services/mock_faq_service.dart';
import '../../features/faq/domain/repositories/faq_repository.dart';
import '../../features/faq/presentation/bloc/faq_bloc.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';
import '../../features/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/notifications/data/services/mock_notification_service.dart';
import '../../features/notifications/data/services/notification_service.dart';
import '../../features/notifications/domain/repositories/notification_repository.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/presentation/bloc/onboarding_bloc.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/splash/presentation/bloc/splash_bloc.dart';
import '../../features/subscription/data/repositories/subscription_repository_impl.dart';
import '../../features/subscription/data/services/mock_subscription_service.dart';
import '../../features/subscription/data/services/subscription_service.dart';
import '../../features/subscription/domain/repositories/subscription_repository.dart';
import '../../features/subscription/presentation/bloc/payment/payment_bloc.dart';
import '../../features/subscription/presentation/bloc/pricing/pricing_bloc.dart';
import '../../features/subscription/presentation/payment_args.dart';
import '../../features/tenders/data/repositories/tender_repository_impl.dart';
import '../../features/tenders/data/services/mock_tender_service.dart';
import '../../features/tenders/data/services/tender_service.dart';
import '../../features/tenders/domain/entities/tender_filter.dart';
import '../../features/tenders/domain/repositories/tender_repository.dart';
import '../../features/tenders/presentation/bloc/saved/saved_tenders_bloc.dart';
import '../../features/tenders/presentation/bloc/tender_detail/tender_detail_bloc.dart';
import '../../features/tenders/presentation/bloc/tender_filter/tender_filter_bloc.dart';
import '../../features/tenders/presentation/bloc/tender_list/tender_list_bloc.dart';

/// Service locator.
final sl = GetIt.instance;

/// Asılılıqların qeydiyyatı.
///
/// Real API hazır olanda yalnız **Services** bölməsi dəyişəcək: `Mock…Service`
/// əvəzinə `Remote…Service` (Dio/http ilə) qeydiyyatdan keçirilir. Repository,
/// bloc və UI qatları toxunulmaz qalır.
Future<void> configureDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  sl
    // Core
    ..registerSingleton<LocalStorage>(LocalStorage(prefs))

    // Services (mock)
    ..registerLazySingleton<AuthService>(() => MockAuthService(sl()))
    ..registerLazySingleton<TenderService>(() => MockTenderService(sl()))
    ..registerLazySingleton<CategoryService>(() => MockCategoryService(sl()))
    ..registerLazySingleton<NotificationService>(MockNotificationService.new)
    ..registerLazySingleton<SubscriptionService>(() => MockSubscriptionService(sl()))
    ..registerLazySingleton<FaqService>(() => const MockFaqService())

    // Repositories
    ..registerLazySingleton<SettingsRepository>(() => SettingsRepositoryImpl(sl()))
    ..registerLazySingleton<OnboardingRepository>(() => OnboardingRepositoryImpl(sl()))
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl(), sl()))
    ..registerLazySingleton<TenderRepository>(() => TenderRepositoryImpl(sl()))
    ..registerLazySingleton<CategoryRepository>(() => CategoryRepositoryImpl(sl()))
    ..registerLazySingleton<NotificationRepository>(() => NotificationRepositoryImpl(sl()))
    ..registerLazySingleton<SubscriptionRepository>(() => SubscriptionRepositoryImpl(sl()))
    ..registerLazySingleton<FaqRepository>(() => FaqRepositoryImpl(sl()))

    // Tətbiq səviyyəli bloc-lar (bütün ekranlar üçün ortaq)
    ..registerLazySingleton<SettingsBloc>(() => SettingsBloc(sl()))
    ..registerLazySingleton<AuthBloc>(() => AuthBloc(sl()))
    ..registerLazySingleton<SavedTendersBloc>(() => SavedTendersBloc(sl()))
    ..registerLazySingleton<NotificationsBloc>(() => NotificationsBloc(sl()))

    // Ekran bloc-ları (hər açılışda yenisi)
    ..registerFactory<SplashBloc>(() => SplashBloc(sl(), sl()))
    ..registerFactory<OnboardingBloc>(() => OnboardingBloc(sl()))
    ..registerFactory<LoginBloc>(() => LoginBloc(sl()))
    ..registerFactory<RegisterBloc>(() => RegisterBloc(sl()))
    ..registerFactoryParam<VerificationBloc, RegistrationTicket, void>(
      (ticket, _) => VerificationBloc(sl(), ticket),
    )
    ..registerFactory<HomeBloc>(() => HomeBloc(sl(), sl(), sl()))
    ..registerFactory<TenderListBloc>(() => TenderListBloc(sl()))
    ..registerFactoryParam<TenderFilterBloc, TenderFilter, void>(
      (filter, _) => TenderFilterBloc(sl(), sl(), filter),
    )
    ..registerFactoryParam<TenderDetailBloc, String, void>((id, _) => TenderDetailBloc(sl(), id))
    ..registerFactory<CategoriesBloc>(() => CategoriesBloc(sl(), sl()))
    ..registerFactory<PricingBloc>(() => PricingBloc(sl()))
    ..registerFactoryParam<PaymentBloc, PaymentArgs, void>((args, _) => PaymentBloc(sl(), sl(), args))
    ..registerFactory<ProfileBloc>(() => ProfileBloc(sl(), sl()))
    ..registerFactory<FaqBloc>(() => FaqBloc(sl()));
}
