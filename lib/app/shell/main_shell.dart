import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/extensions/context_x.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/widgets/floating_nav_bar.dart';
import '../../features/intel/presentation/bloc/availability/intel_availability_bloc.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../features/tenders/presentation/bloc/tender_list/tender_list_bloc.dart';
import '../di/injection.dart';

/// Qabığın bölmələri; sırası routerdəki `branches` ilə eynidir.
enum ShellTab { home, tenders, analytics, notifications, saved, profile }

/// Alt menyu ilə 5 bölməli qabıq. Bölmələrin vəziyyəti (scroll, filtr) saxlanılır.
///
/// "Analitika" açıq olan hesabda bildirişlər ana səhifədəki zəngdən açılır; bağlı olanda
/// onun yerində "Bildirişlər" durur.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final intelEnabled = context.select((IntelAvailabilityBloc b) => b.state.enabled);
    final hidden = intelEnabled ? ShellTab.notifications : ShellTab.analytics;
    final tabs = [for (final tab in ShellTab.values) if (tab != hidden) tab];
    // Ana səhifə tender siyahısına keçid edə bilsin deyə bloc qabıq səviyyəsindədir.
    return BlocProvider(
      create: (_) => sl<TenderListBloc>(),
      child: Scaffold(
        extendBody: true,
        body: shell,
        bottomNavigationBar: BlocSelector<NotificationsBloc, NotificationsState, int>(
          selector: (s) => s.unreadCount,
          builder: (context, unread) => FloatingNavBar(
            currentIndex: tabs.indexOf(ShellTab.values[shell.currentIndex]),
            onTap: (i) {
              final branch = tabs[i].index;
              shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
            },
            items: [for (final tab in tabs) _item(l10n, tab, unread)],
          ),
        ),
      ),
    );
  }

  static NavItem _item(AppLocalizations l10n, ShellTab tab, int unread) => switch (tab) {
        ShellTab.home => NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: l10n.navHome),
        ShellTab.tenders =>
          NavItem(icon: Icons.list_alt_rounded, activeIcon: Icons.list_alt_rounded, label: l10n.navTenders),
        ShellTab.analytics =>
          NavItem(icon: Icons.bar_chart_rounded, activeIcon: Icons.bar_chart_rounded, label: l10n.navAnalytics),
        ShellTab.notifications => NavItem(
            icon: Icons.notifications_none_rounded,
            activeIcon: Icons.notifications_rounded,
            label: l10n.navNotifications,
            badge: unread,
          ),
        ShellTab.saved =>
          NavItem(icon: Icons.bookmark_border_rounded, activeIcon: Icons.bookmark_rounded, label: l10n.navSaved),
        ShellTab.profile =>
          NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: l10n.navProfile),
      };
}
