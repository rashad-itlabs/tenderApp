import 'package:flutter/material.dart';

import '../extensions/context_x.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

enum BadgeTone { success, warning, danger, primary, neutral, glass }

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, this.tone = BadgeTone.success, this.icon, this.live = false});

  final String label;
  final BadgeTone tone;
  final IconData? icon;

  /// Solda yanıb-sönən "canlı" nöqtə.
  final bool live;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (bg, fg) = switch (tone) {
      BadgeTone.success => (p.successSoft, p.success),
      BadgeTone.warning => (p.warningSoft, p.warning),
      BadgeTone.danger => (p.dangerSoft, p.danger),
      BadgeTone.primary => (p.primarySoft, p.primaryStrong),
      BadgeTone.neutral => (p.surfaceMuted, p.textSecondary),
      BadgeTone.glass => (Colors.white.withValues(alpha: .2), AppColors.white),
    };
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (live) ...[const LiveDot(size: 6), const SizedBox(width: 5)],
          if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 4)],
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg, height: 1.1)),
        ],
      ),
    );
  }
}

/// Yaşıl "canlı" nöqtə (halqa ilə).
class LiveDot extends StatelessWidget {
  const LiveDot({super.key, this.size = 8});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.emerald500,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: AppColors.emerald500.withValues(alpha: .25), spreadRadius: size / 2)],
      ),
    );
  }
}
