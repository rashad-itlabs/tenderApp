import 'package:flutter/material.dart';

import '../extensions/context_x.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// İncə irəliləyiş zolağı.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value, this.height = 6, this.onColor = false});

  final double value;
  final double height;

  /// Rəngli (qradiyent) fon üzərində: ağ dolğu.
  final bool onColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: onColor ? Colors.white.withValues(alpha: .22) : p.surfaceMuted)),
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: value.clamp(0, 1),
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: onColor ? AppColors.white : null,
                    gradient: onColor ? null : p.primaryGradient,
                    borderRadius: BorderRadius.circular(height / 2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum IconTone { primary, success, warning, danger, muted }

/// Yumşaq fonlu kvadrat ikon qutusu.
class IconBox extends StatelessWidget {
  const IconBox({super.key, required this.icon, this.tone = IconTone.primary, this.size = 40, this.iconSize = 20, this.background});

  final IconData icon;
  final IconTone tone;
  final double size;
  final double iconSize;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (bg, fg) = switch (tone) {
      IconTone.primary => (p.primarySoft, p.primaryStrong),
      IconTone.success => (p.successSoft, p.success),
      IconTone.warning => (p.warningSoft, p.warning),
      IconTone.danger => (p.dangerSoft, p.danger),
      IconTone.muted => (p.surfaceMuted, p.textMuted),
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background ?? bg, borderRadius: BorderRadius.circular(size * .3)),
      child: Icon(icon, size: iconSize, color: fg),
    );
  }
}

/// Dairəvi işarə qutusu (Variant B — yumru).
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({super.key, required this.value, this.size = 24});

  final bool value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: value ? p.primaryGradient : null,
        color: value ? null : p.surface,
        border: Border.all(color: value ? Colors.transparent : p.border, width: 1.6),
      ),
      child: value ? Icon(Icons.check_rounded, size: size * .66, color: AppColors.white) : null,
    );
  }
}

class AppRadio extends StatelessWidget {
  const AppRadio({super.key, required this.selected, this.size = 22, this.onColor = false});

  final bool selected;
  final double size;
  final bool onColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final active = onColor ? AppColors.white : p.primary;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: onColor && selected ? AppColors.blue700 : p.surface,
        border: Border.all(color: selected ? active : (onColor ? Colors.white54 : p.border), width: selected ? 7 : 2),
      ),
    );
  }
}

/// "və ya" ayırıcısı.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(child: Divider(color: p.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(label, style: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
        ),
        Expanded(child: Divider(color: p.border)),
      ],
    );
  }
}

/// Alt pəncərənin üstündəki tutacaq.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: 40,
          height: 5,
          margin: const EdgeInsets.only(top: 10, bottom: 4),
          decoration: BoxDecoration(color: context.palette.border, borderRadius: AppRadius.pillAll),
        ),
      );
}

/// `**qalın**` işarələməsini dəstəkləyən sadə mətn.
class MarkupText extends StatelessWidget {
  const MarkupText(this.text, {super.key, this.style, this.boldColor});

  final String text;
  final TextStyle? style;
  final Color? boldColor;

  @override
  Widget build(BuildContext context) {
    final parts = text.split('**');
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < parts.length; i++)
            TextSpan(
              text: parts[i],
              style: i.isOdd
                  ? TextStyle(fontWeight: FontWeight.w700, color: boldColor ?? context.palette.textPrimary)
                  : null,
            ),
        ],
      ),
      style: style,
    );
  }
}
