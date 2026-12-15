import 'package:flutter/material.dart';

import '../extensions/context_x.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';

enum AppChipStyle {
  /// Seçiləndə mavi qradiyent (sürətli filtrlər, kateqoriyalar).
  filled,

  /// Seçiləndə yumşaq mavi fon + işarə (filtr pəncərəsi).
  soft,

  /// Qradiyent başlıq üzərində.
  glass,
}

class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.count,
    this.icon,
    this.dotColor,
    this.style = AppChipStyle.filled,
    this.dense = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final int? count;
  final IconData? icon;
  final Color? dotColor;
  final AppChipStyle style;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final (Color? bg, Gradient? gradient, Color border, Color fg, Color countBg, Color countFg) = switch ((style, selected)) {
      (AppChipStyle.filled, true) => (null, p.primaryGradient, Colors.transparent, AppColors.white, Colors.white24, AppColors.white),
      (AppChipStyle.filled, false) => (p.surface, null, p.border, p.textSecondary, p.surfaceMuted, p.textMuted),
      (AppChipStyle.soft, true) => (p.primarySoft, null, p.primary, p.primaryStrong, p.surface, p.primaryStrong),
      (AppChipStyle.soft, false) => (p.surface, null, p.border, p.textSecondary, p.surfaceMuted, p.textMuted),
      (AppChipStyle.glass, true) => (AppColors.white, null, AppColors.white, AppColors.blue700, AppColors.blue100, AppColors.blue700),
      (AppChipStyle.glass, false) => (AppPalette.glass, null, AppPalette.glassBorder, AppPalette.onHeader, Colors.white24, AppPalette.onHeader),
    };

    final leadingIcon = style == AppChipStyle.soft && selected ? Icons.check_rounded : icon;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: dense ? 34 : 36,
      decoration: BoxDecoration(
        color: bg,
        gradient: gradient,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: border),
      ),
      child: Material(
        type: MaterialType.transparency,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: dense ? 12 : 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leadingIcon != null) ...[Icon(leadingIcon, size: 16, color: fg), const SizedBox(width: 6)],
                if (dotColor != null) ...[
                  Container(width: 7, height: 7, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(fontSize: dense ? 12.5 : 13, fontWeight: FontWeight.w600, color: fg),
                ),
                if (count != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: countBg, borderRadius: AppRadius.pillAll),
                    child: Text(
                      '$count',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: countFg),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Üfüqi sürüşən chip sırası.
class ChipRow extends StatelessWidget {
  const ChipRow({super.key, required this.children, this.padding = EdgeInsets.zero});

  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => children[i],
      ),
    );
  }
}
