import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/analytics/app_events.dart';
import '../core/extensions/context_x.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/bloc/auth/auth_bloc.dart';
import '../features/intel/presentation/bloc/availability/intel_availability_bloc.dart';
import '../features/intel/presentation/bloc/follows/follows_bloc.dart';
import '../features/notifications/data/push/push_messaging.dart';
import '../features/notifications/data/push/push_service.dart';
import '../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../features/notifications/presentation/push_route.dart';
import '../features/settings/domain/repositories/settings_repository.dart';
import '../features/settings/presentation/bloc/settings_bloc.dart';
import '../features/tenders/presentation/bloc/saved/saved_tenders_bloc.dart';
import 'di/injection.dart';
import 'router/app_router.dart';
import 'router/app_routes.dart';
import 'router/app_screens.dart';

class TenderApp extends StatefulWidget {
  const TenderApp({super.key});

  @override
  State<TenderApp> createState() => _TenderAppState();
}

class _TenderAppState extends State<TenderApp> {
  late final AuthBloc _auth = sl<AuthBloc>();
  late final GoRouter _router = createRouter(_auth);
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  final _push = sl<PushService>();
  final _events = sl<AppEvents>();
  late final List<StreamSubscription<PushMessage>> _pushes;

  /// Toxunulan push: splash bitəndən sonra açılır.
  PushMessage? _tap;

  @override
  void initState() {
    super.initState();
    _pushes = [_push.taps.listen(_onPushTap), _push.arrivals.listen(_onArrival)];
    _router.routerDelegate
      ..addListener(_openTap)
      ..addListener(_onRoute);
    _events.start(byPush: _push.launch.then((message) => message != null));
  }

  @override
  void dispose() {
    for (final s in _pushes) {
      unawaited(s.cancel());
    }
    _router.routerDelegate
      ..removeListener(_openTap)
      ..removeListener(_onRoute);
    _router.dispose();
    _events.dispose();
    super.dispose();
  }

  /// Ekranlar bir yerdə sayılır: `go`, `push`, geri və alt menyunun bölmələri arasında keçid.
  void _onRoute() => _events.screen(screenOf(_router));

  /// Sistemin bildirişinə toxunuş; tətbiqin içindəki qısa xəbər bura daxil deyil.
  void _onPushTap(PushMessage message) {
    _events.pushOpened(message.data['kind']);
    _onTap(message);
  }

  void _onTap(PushMessage message) {
    _tap = message;
    _openTap();
  }

  void _openTap() {
    final message = _tap;
    if (message == null || !_auth.state.isAuthenticated) return;
    // Splash öz yönləndirməsi ilə bu ekranı əvəz edərdi.
    if (_router.routerDelegate.currentConfiguration.uri.path == AppRoutes.splash) return;
    _tap = null;
    sl<NotificationsBloc>().add(NotificationPushOpened(pushNotificationId(message.data)));
    unawaited(_router.push(pushRoute(message.data)));
  }

  /// Tətbiq açıq ikən sistem push-u göstərmir: siyahı yenilənir, aşağıda qısa xəbər çıxır.
  void _onArrival(PushMessage message) {
    sl<NotificationsBloc>().add(const NotificationsStarted());
    final context = _messenger.currentContext;
    final title = message.title;
    if (context == null || title == null) return;
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
          action: SnackBarAction(label: context.l10n.pushView, onPressed: () => _onTap(message)),
        ),
      );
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
            unawaited(_push.start());
            saved.add(const SavedTendersStarted());
            notifications.add(const NotificationsStarted());
            intel.add(const IntelAvailabilityRequested());
          } else {
            // Çıxışda qeydiyyat artıq silinib; sessiyanın vaxtı bitəndə server onu özü bağlayır.
            unawaited(_push.stop(unregister: false));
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
            scaffoldMessengerKey: _messenger,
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
