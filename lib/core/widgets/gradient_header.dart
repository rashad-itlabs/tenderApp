import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../extensions/context_x.dart';
import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';
import 'glass_icon_button.dart';

/// Variant B-nin əsas elementi: aşağı küncləri yuvarlaq mavi qradiyent başlıq.
/// İçindəki mətn və ikonlar avtomatik ağ olur.
class GradientHeader extends StatelessWidget {
  const GradientHeader({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.only(bottom: 16),
    this.rounded = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ClipRRect(
        borderRadius: rounded
            ? const BorderRadius.vertical(bottom: Radius.circular(AppRadius.header))
            : BorderRadius.zero,
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: context.palette.headerGradient),
          child: Stack(
            children: [
              const Positioned(right: -110, top: -120, child: _Glow(size: 300)),
              const Positioned(left: -90, bottom: -150, child: _Ring(size: 240)),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: padding,
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(color: AppPalette.onHeader),
                    child: IconTheme.merge(
                      data: const IconThemeData(color: AppPalette.onHeader),
                      child: child,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Colors.white.withValues(alpha: .2), Colors.white.withValues(alpha: 0)],
              stops: const [0, .68],
            ),
          ),
        ),
      );
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: .14)),
          ),
        ),
      );
}

/// Qradiyent başlıq içindəki üst sətir: geri düyməsi, başlıq, əməliyyatlar.
class HeaderAppBar extends StatelessWidget {
  const HeaderAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = true,
    this.actions = const [],
    this.onBack,
  });

  final String title;
  final Widget? subtitle;
  final bool showBack;
  final List<Widget> actions;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final titleStyle = showBack ? context.text.titleLarge : context.text.headlineMedium;
    return SizedBox(
      height: subtitle == null ? 56 : 62,
      child: Padding(
        padding: EdgeInsets.fromLTRB(showBack ? 12 : 20, 0, 16, 0),
        child: Row(
          children: [
            if (showBack) ...[
              GlassIconButton(
                icon: Icons.arrow_back_rounded,
                onTap: onBack ?? () => context.canPop() ? context.pop() : context.go('/'),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: titleStyle?.copyWith(color: AppPalette.onHeader),
                  ),
                  if (subtitle != null) ...[const SizedBox(height: 2), subtitle!],
                ],
              ),
            ),
            for (final a in actions) ...[const SizedBox(width: 8), a],
          ],
        ),
      ),
    );
  }
}
