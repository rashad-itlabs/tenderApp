import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/extensions/context_x.dart';
import '../../core/widgets/floating_nav_bar.dart';
import '../../features/notifications/presentation/bloc/notifications_bloc.dart';
import '../../features/tenders/presentation/bloc/tender_list/tender_list_bloc.dart';
import '../di/injection.dart';

/// Alt menyu ilə 5 bölməli qabıq. Bölmələrin vəziyyəti (scroll, filtr) saxlanılır.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Ana səhifə tender siyahısına keçid edə bilsin deyə bloc qabıq səviyyəsindədir.
    return BlocProvider(
      create: (_) => sl<TenderListBloc>(),
      child: Scaffold(
        extendBody: true,
        body: shell,
        bottomNavigationBar: BlocSelector<NotificationsBloc, NotificationsState, int>(
          selector: (s) => s.unreadCount,
          builder: (context, unread) => FloatingNavBar(
            currentIndex: shell.currentIndex,
            onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
            items: [
              NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: l10n.navHome),
              NavItem(icon: Icons.list_alt_rounded, activeIcon: Icons.list_alt_rounded, label: l10n.navTenders),
              NavItem(
                icon: Icons.notifications_none_rounded,
                activeIcon: Icons.notifications_rounded,
                label: l10n.navNotifications,
                badge: unread,
              ),
              NavItem(icon: Icons.bookmark_border_rounded, activeIcon: Icons.bookmark_rounded, label: l10n.navSaved),
              NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: l10n.navProfile),
            ],
          ),
        ),
      ),
    );
  }
}
