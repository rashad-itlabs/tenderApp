import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/generated/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/bloc/auth/auth_bloc.dart';
import '../features/intel/presentation/bloc/availability/intel_availability_bloc.dart';
import '../features/intel/presentation/bloc/follows/follows_bloc.dart';
import '../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../features/settings/domain/repositories/settings_repository.dart';
import '../features/settings/presentation/bloc/settings_bloc.dart';
import '../features/tenders/presentation/bloc/saved/saved_tenders_bloc.dart';
import 'di/injection.dart';
import 'router/app_router.dart';

class TenderApp extends StatefulWidget {
  const TenderApp({super.key});

  @override
  State<TenderApp> createState() => _TenderAppState();
}

class _TenderAppState extends State<TenderApp> {
  late final AuthBloc _auth = sl<AuthBloc>();
  late final GoRouter _router = createRouter(_auth);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<SettingsBloc>()),
        BlocProvider.value(value: _auth),
        BlocProvider.value(value: sl<SavedTendersBloc>()),
        BlocProvider.value(value: sl<NotificationsBloc>()),
        BlocProvider.value(value: sl<FollowsBloc>()),
        BlocProvider.value(value: sl<IntelAvailabilityBloc>()),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (context, state) {
          // Sessiyaya bağlı ortaq məlumatlar.
          final saved = context.read<SavedTendersBloc>();
          final notifications = context.read<NotificationsBloc>();
          final intel = context.read<IntelAvailabilityBloc>();
          if (state.isAuthenticated) {
            saved.add(const SavedTendersStarted());
            notifications.add(const NotificationsStarted());
            intel.add(const IntelAvailabilityRequested());
          } else {
            saved.add(const SavedTendersCleared());
            notifications.add(const NotificationsCleared());
            intel.add(const IntelAvailabilityCleared());
            // İzlənən şirkətlər "Rəqiblər" açılanda yüklənir.
            context.read<FollowsBloc>().add(const FollowsCleared());
          }
        },
        child: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, settings) => MaterialApp.router(
            title: 'Tender.az',
            debugShowCheckedModeBanner: false,
            routerConfig: _router,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            localeListResolutionCallback: _resolveLocale,
          ),
        ),
      ),
    );
  }

  /// Sistem dili dəstəklənmirsə — Azərbaycan dili.
  static Locale _resolveLocale(List<Locale>? preferred, Iterable<Locale> supported) {
    for (final locale in preferred ?? const <Locale>[]) {
      if (SupportedLanguages.codes.contains(locale.languageCode)) return Locale(locale.languageCode);
    }
    return const Locale(SupportedLanguages.fallback);
  }
}
