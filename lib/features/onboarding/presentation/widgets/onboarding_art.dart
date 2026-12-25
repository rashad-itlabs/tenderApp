import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../../tenders/presentation/tender_labels.dart';

/// Onboarding illüstrasiyaları: real UI elementlərindən yığılmış "canlı" səhnələr.
class LiveTendersArt extends StatelessWidget {
  const LiveTendersArt({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    const rows = [
      (CategoryCode.construction, 124500, .62),
      (CategoryCode.it, 68400, .78),
      (CategoryCode.medical, 92300, .5),
    ];
    return _ArtFrame(
      children: [
        Positioned(
          left: 20,
          right: 20,
          top: 30,
          child: _MiniCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const LiveDot(),
                    const SizedBox(width: 10),
                    Text(l10n.artLiveTenders, style: context.text.titleSmall),
                  ],
                ),
                const SizedBox(height: 6),
                for (final (code, amount, width) in rows) ...[
                  Divider(color: p.divider, height: 14),
                  Row(
                    children: [
                      _Pill(label: code.shortLabel(l10n)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: width,
                            child: Container(
                              height: 8,
                              decoration: BoxDecoration(color: p.surfaceMuted, borderRadius: AppRadius.pillAll),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        Formatters.money(amount),
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: p.success),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: _FloatingPill(icon: Icons.emoji_events_rounded, iconColor: p.success, label: l10n.artPrices, color: p.success),
        ),
        Positioned(
          left: 44,
          right: 12,
          bottom: 14,
          child: _NotificationCard(
            kickerIcon: Icons.campaign_rounded,
            kicker: l10n.artNewTender,
            kickerColor: p.warning,
            title: l10n.artSampleTender,
            footer: Row(
              children: [
                StatusBadge(label: l10n.statusActive),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l10n.artSampleOrg, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CategoriesArt extends StatelessWidget {
  const CategoriesArt({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    const rows = [
      (CategoryCode.construction, true),
      (CategoryCode.it, true),
      (CategoryCode.medical, false),
      (CategoryCode.transport, false),
    ];
    return _ArtFrame(
      children: [
        Positioned(
          left: 20,
          right: 20,
          top: 30,
          child: _MiniCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text(l10n.categoriesTitle, style: context.text.titleSmall)),
                    Text('2 / ${CategoryCode.values.length}', style: TextStyle(fontWeight: FontWeight.w800, color: p.primary)),
                  ],
                ),
                const SizedBox(height: 8),
                for (final (code, checked) in rows)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        IconBox(icon: code.icon, size: 34, iconSize: 18, tone: checked ? IconTone.primary : IconTone.muted),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            code.label(l10n),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: p.textPrimary),
                          ),
                        ),
                        AppCheckbox(value: checked, size: 22),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: _FloatingPill(icon: Icons.tune_rounded, iconColor: p.primary, label: l10n.filterSelected(2), color: p.primaryStrong),
        ),
      ],
    );
  }
}

class CountdownArt extends StatelessWidget {
  const CountdownArt({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final deadline = DateTime.now().add(const Duration(days: 2, hours: 14, minutes: 30));
    Widget unit(String value, String label) => Text.rich(
          TextSpan(
            text: value,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: p.textPrimary, letterSpacing: -.5),
            children: [
              TextSpan(text: ' $label  ', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.textMuted)),
            ],
          ),
        );

    return _ArtFrame(
      children: [
        Positioned(
          left: 20,
          right: 20,
          top: 30,
          child: _MiniCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.hourglass_bottom_rounded, size: 18, color: p.primary),
                    const SizedBox(width: 6),
                    Expanded(child: Text(l10n.timeLeftTitle, style: context.text.labelMedium)),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(children: [unit('02', l10n.unitDays), unit('14', l10n.unitHours), unit('30', l10n.unitMinutes)]),
                const SizedBox(height: 10),
                const AppProgressBar(value: .72),
              ],
            ),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: _FloatingPill(icon: Icons.schedule_rounded, iconColor: p.warning, label: l10n.artUrgent, color: p.warning),
        ),
        Positioned(
          left: 44,
          right: 12,
          bottom: 14,
          child: _NotificationCard(
            kickerIcon: Icons.priority_high_rounded,
            kicker: l10n.kickerUrgent,
            kickerColor: p.warning,
            title: l10n.notifUrgentTitle(2),
            footer: Text(l10n.deadlineAt(Formatters.dateTime(deadline)), style: context.text.bodySmall),
          ),
        ),
      ],
    );
  }
}

// ——— Ortaq hissələr ———

class _ArtFrame extends StatelessWidget {
  const _ArtFrame({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: 310,
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: context.palette.headerGradient),
          child: Stack(
            children: [
              const Positioned.fill(child: CustomPaint(painter: _GridPainter())),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .07)
      ..strokeWidth = 1;
    const step = 30.0;
    for (var x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 30, offset: const Offset(0, 14), spreadRadius: -12)],
      ),
      child: child,
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.kickerIcon,
    required this.kicker,
    required this.kickerColor,
    required this.title,
    required this.footer,
  });

  final IconData kickerIcon;
  final String kicker;
  final Color kickerColor;
  final String title;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    return _MiniCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(gradient: p.primaryGradient, borderRadius: BorderRadius.circular(11)),
                child: const Icon(Icons.mail_rounded, size: 19, color: AppColors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.artNotifTitle, style: context.text.labelLarge?.copyWith(fontSize: 14)),
                    Text(l10n.artNotifMeta, style: context.text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(kickerIcon, size: 15, color: kickerColor),
              const SizedBox(width: 4),
              Text(kicker, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: .3, color: kickerColor)),
            ],
          ),
          const SizedBox(height: 3),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleSmall?.copyWith(fontSize: 14)),
          const SizedBox(height: 8),
          footer,
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: p.primarySoft, borderRadius: AppRadius.pillAll),
      child: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: p.primaryStrong)),
    );
  }
}

class _FloatingPill extends StatelessWidget {
  const _FloatingPill({required this.icon, required this.iconColor, required this.label, required this.color});

  final IconData icon;
  final Color iconColor;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: AppRadius.pillAll,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .2), blurRadius: 16, offset: const Offset(0, 6), spreadRadius: -6)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: iconColor),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
