import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/misc.dart';
import '../../../subscription/domain/entities/subscription_plan.dart';
import '../../../subscription/presentation/plan_labels.dart';
import '../../../tenders/presentation/tender_labels.dart';
import '../../domain/entities/app_notification.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final n = notification;
    final (icon, tone, kicker) = switch (n.type) {
      NotificationType.newTender => (Icons.description_rounded, IconTone.primary, l10n.kickerNewTender),
      NotificationType.deadlineSoon => (Icons.priority_high_rounded, IconTone.warning, l10n.kickerUrgent),
      NotificationType.deadlineChanged => (Icons.event_repeat_rounded, IconTone.warning, l10n.kickerChanged),
      NotificationType.subscription => (Icons.workspace_premium_rounded, IconTone.success, l10n.kickerSubscription),
      NotificationType.planEnding => (Icons.hourglass_bottom_rounded, IconTone.warning, l10n.kickerPlanEnding),
      NotificationType.profile => (Icons.verified_user_rounded, IconTone.primary, l10n.kickerProfile),
    };
    final kickerColor = switch (tone) {
      IconTone.warning => p.warning,
      IconTone.success => p.success,
      _ => p.primary,
    };

    return Material(
      color: n.isRead ? Colors.transparent : p.primarySoft.withValues(alpha: p.primarySoft.a * .6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBox(icon: icon, tone: tone, size: 44, iconSize: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.upper(kicker),
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: .4, color: kickerColor),
                          ),
                        ),
                        Text(_timeLabel(l10n, n.createdAt), style: context.text.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Text(_title(l10n), style: context.text.titleSmall?.copyWith(height: 1.3))),
                        if (!n.isRead)
                          Container(
                            margin: const EdgeInsets.only(left: 10, top: 6),
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(color: p.primary, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                    if (_subtitle(l10n) case final subtitle?) ...[
                      const SizedBox(height: 4),
                      Text(subtitle, style: context.text.bodySmall?.copyWith(fontSize: 13, height: 1.4)),
                    ],
                    if (n.channels.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final c in NotificationChannel.values.where(n.channels.contains)) _ChannelPill(channel: c),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _title(AppLocalizations l10n) {
    final n = notification;
    // Serverin bildirişi öz mətni ilə gəlir.
    if (n.title case final title?) return title;
    return switch (n.type) {
      NotificationType.newTender => n.tenderTitle ?? '',
      NotificationType.deadlineSoon => l10n.notifUrgentTitle(n.count ?? 1),
      NotificationType.subscription => l10n.notifSubscriptionTitle(PlanCode.fromKey(n.planName ?? '').fullName(l10n)),
      NotificationType.profile => l10n.notifProfileTitle,
      NotificationType.deadlineChanged || NotificationType.planEnding => '',
    };
  }

  String? _subtitle(AppLocalizations l10n) {
    final n = notification;
    if (n.title != null) return n.body;
    return switch (n.type) {
      NotificationType.newTender => [n.category?.label(l10n), n.organization].whereType<String>().join(' · '),
      NotificationType.deadlineSoon => n.date == null ? null : l10n.deadlineAt(Formatters.dateTime(n.date!)),
      NotificationType.subscription => n.date == null ? null : l10n.planEndsOn(Formatters.date(n.date!)),
      NotificationType.profile => l10n.notifProfileBody,
      NotificationType.deadlineChanged || NotificationType.planEnding => null,
    };
  }

  static String _timeLabel(AppLocalizations l10n, DateTime at) {
    final now = DateTime.now();
    final diff = now.difference(at);
    if (isSameDay(at, now)) {
      if (diff.inMinutes < 60) return l10n.minutesAgo(diff.inMinutes.clamp(1, 59));
      return l10n.hoursAgo(diff.inHours);
    }
    if (isSameDay(at, now.subtract(const Duration(days: 1)))) return Formatters.time(at);
    return Formatters.date(at);
  }
}

bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

class _ChannelPill extends StatelessWidget {
  const _ChannelPill({required this.channel});

  final NotificationChannel channel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final (icon, label) = switch (channel) {
      NotificationChannel.email => (Icons.mail_rounded, l10n.channelEmail),
      NotificationChannel.whatsapp => (Icons.chat_rounded, l10n.channelWhatsapp),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: p.surfaceMuted, borderRadius: AppRadius.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: p.textSecondary),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.textSecondary)),
        ],
      ),
    );
  }
}
