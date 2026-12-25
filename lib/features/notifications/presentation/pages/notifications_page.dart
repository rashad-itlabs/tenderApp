import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../subscription/presentation/widgets/locked_view.dart';
import '../../domain/entities/app_notification.dart';
import '../bloc/notifications_bloc.dart';
import '../widgets/notification_tile.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key, this.isTab = false});

  /// Alt menyunun bölməsidir: geri düyməsi yoxdur, siyahının altında menyuya yer qalır.
  final bool isTab;

  Future<void> _refresh(BuildContext context) {
    final completer = Completer<void>();
    context.read<NotificationsBloc>().add(NotificationsStarted(completer: completer));
    return completer.future;
  }

  void _open(BuildContext context, AppNotification n) {
    context.read<NotificationsBloc>().add(NotificationOpened(n.id));
    switch (n.type) {
      case NotificationType.newTender || NotificationType.deadlineSoon || NotificationType.deadlineChanged
          when n.tenderId != null:
        context.push(AppRoutes.tender(n.tenderId!));
      case NotificationType.deadlineSoon:
        context.go(AppRoutes.saved);
      case NotificationType.subscription:
        context.go(AppRoutes.profile);
      case NotificationType.planEnding:
        context.push(AppRoutes.pricing);
      case NotificationType.profile:
        context.push(AppRoutes.categories);
      case NotificationType.newTender || NotificationType.deadlineChanged:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: BlocBuilder<NotificationsBloc, NotificationsState>(
        builder: (context, state) {
          final bloc = context.read<NotificationsBloc>();
          return Column(
            children: [
              GradientHeader(
                padding: const EdgeInsets.only(top: 8, bottom: 20),
                child: Column(
                  children: [
                    HeaderAppBar(
                      title: l10n.notificationsTitle,
                      showBack: !isTab,
                      actions: [
                        IconButton(
                          tooltip: l10n.pushSettingsTitle,
                          onPressed: () => context.push(AppRoutes.pushSettings),
                          color: AppPalette.onHeader,
                          icon: const Icon(Icons.tune_rounded, size: 22),
                        ),
                        TextButton.icon(
                          onPressed: state.unreadCount == 0 ? null : () => bloc.add(const NotificationsAllRead()),
                          style: TextButton.styleFrom(
                            foregroundColor: AppPalette.onHeader,
                            disabledForegroundColor: AppPalette.onHeaderFaint,
                          ),
                          icon: const Icon(Icons.done_all_rounded, size: 20),
                          label: Text(l10n.markAllRead),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                      child: SegmentedTabs(
                        onHeader: true,
                        selectedIndex: state.tab.index,
                        onChanged: (i) => bloc.add(NotificationsTabChanged(NotificationTab.values[i])),
                        items: [
                          SegmentItem(l10n.commonAll, badge: state.unreadCount > 0 ? state.unreadCount : null),
                          SegmentItem(l10n.tabTenders),
                          SegmentItem(l10n.tabSystem),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _refresh(context),
                  child: _body(context, state),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, NotificationsState state) {
    final l10n = context.l10n;
    final padding = EdgeInsets.fromLTRB(AppSpacing.page, 6, AppSpacing.page, isTab ? 120 : 40);
    if (state.items.isEmpty && state.status.isLoading) return const LoadingView();
    if (state.items.isEmpty && state.status == LoadStatus.failure) {
      return ListView(
        padding: padding,
        children: [
          LoadErrorView(
            failure: state.failure!,
            onRetry: () => context.read<NotificationsBloc>().add(const NotificationsStarted()),
          ),
        ],
      );
    }
    final visible = state.visible;
    if (visible.isEmpty) {
      return ListView(
        padding: padding,
        children: [
          EmptyView(
            icon: Icons.notifications_off_outlined,
            title: l10n.emptyNotifications,
            subtitle: l10n.emptyNotificationsHint,
          ),
        ],
      );
    }

    final now = DateTime.now();
    final groups = <String, List<AppNotification>>{};
    for (final n in visible) {
      final key = isSameDay(n.createdAt, now)
          ? l10n.groupToday
          : isSameDay(n.createdAt, now.subtract(const Duration(days: 1)))
              ? l10n.groupYesterday
              : l10n.groupEarlier;
      groups.putIfAbsent(key, () => []).add(n);
    }

    return ListView(
      padding: padding,
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        for (final entry in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
            child: Text(entry.key, style: context.text.labelSmall?.copyWith(color: context.palette.textMuted)),
          ),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < entry.value.length; i++) ...[
                  if (i > 0) Divider(color: context.palette.divider, height: 1),
                  NotificationTile(notification: entry.value[i], onTap: () => _open(context, entry.value[i])),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
