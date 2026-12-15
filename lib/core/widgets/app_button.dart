import 'package:flutter/material.dart';

import '../extensions/context_x.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

enum AppButtonVariant { primary, secondary, white, ghost, danger }

enum AppButtonSize { large, medium }

/// Hap formalı düymə (Variant B). Primary — mavi qradiyent və kölgə.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.leading,
    this.trailing,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? leading;
  final IconData? trailing;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final enabled = onPressed != null && !loading;
    final height = size == AppButtonSize.large ? 52.0 : 44.0;
    final fontSize = size == AppButtonSize.large ? 15.0 : 13.5;

    final (Color? bg, Gradient? gradient, Color fg, List<BoxShadow> shadow) = switch (variant) {
      AppButtonVariant.primary => (null, p.primaryGradient, AppColors.white, enabled ? p.primaryShadow : const <BoxShadow>[]),
      AppButtonVariant.secondary => (p.surfaceMuted, null, p.textPrimary, const <BoxShadow>[]),
      AppButtonVariant.white => (AppColors.white, null, AppColors.blue700, const <BoxShadow>[]),
      AppButtonVariant.ghost => (Colors.transparent, null, p.primary, const <BoxShadow>[]),
      AppButtonVariant.danger => (p.dangerSoft, null, p.danger, const <BoxShadow>[]),
    };

    final content = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leading != null) ...[Icon(leading, size: 20, color: fg), const SizedBox(width: 8)],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: fg),
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), Icon(trailing, size: 20, color: fg)],
            ],
          );

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: enabled || loading ? 1 : .5,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          gradient: gradient,
          borderRadius: AppRadius.pillAll,
          boxShadow: shadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            child: SizedBox(
              height: height,
              width: expand ? double.infinity : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Center(child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Mətn şəklində link (məs. "Şifrəni unutmusunuz?").
class AppLink extends StatelessWidget {
  const AppLink({super.key, required this.label, this.onTap, this.color, this.fontSize = 13});

  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: color ?? (onTap == null ? context.palette.textMuted : context.palette.primary),
          ),
        ),
      ),
    );
  }
}
