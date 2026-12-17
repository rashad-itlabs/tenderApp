import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../extensions/context_x.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

class NavItem {
  const NavItem({required this.icon, required this.activeIcon, required this.label, this.badge = 0});

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badge;
}

/// Üzən hap formalı alt menyu: aktiv element qradiyent fonda ad ilə göstərilir.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({super.key, required this.items, required this.currentIndex, required this.onTap});

  final List<NavItem> items;

  /// `-1` — açıq bölmə menyuda yoxdur.
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.background.withValues(alpha: 0), p.background],
          stops: const [0, .5],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 30, 16, math.max(bottom, 16)),
        child: Container(
          height: AppSpacing.navHeight,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: p.navBackground,
            borderRadius: BorderRadius.circular(AppSpacing.navHeight / 2),
            boxShadow: p.navShadow,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final (idle, active) = width < _regularWidth ? (8.0, 12.0) : (12.0, 15.0);
              final labelSpace = width - (items.length - 1) * (_iconSize + 2 * idle) - _iconSize - _labelGap - 2 * active;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < items.length; i++)
                    _NavButton(
                      item: items[i],
                      active: i == currentIndex,
                      padding: i == currentIndex ? active : idle,
                      maxLabelWidth: math.max(0, labelSpace),
                      onTap: () => onTap(i),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// 390 px enli ekranda menyunun daxili eni; bundan dar ekranda aralıqlar kiçilir ki,
  /// açıq bölmənin adı sığsın.
  static const double _regularWidth = 338;
}

const double _iconSize = 24;
const double _labelGap = 7;

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.active,
    required this.padding,
    required this.maxLabelWidth,
    required this.onTap,
  });

  final NavItem item;
  final bool active;
  final double padding;

  /// Böyük şriftdə ad menyunu kənara itələmir, "…" ilə qısalır.
  final double maxLabelWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = active ? AppColors.white : p.textMuted;
    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          height: 48,
          padding: EdgeInsets.symmetric(horizontal: padding),
          decoration: BoxDecoration(
            gradient: active ? p.primaryGradient : null,
            borderRadius: AppRadius.pillAll,
            boxShadow: active ? p.primaryShadow : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: item.badge > 0,
                label: Text('${item.badge}'),
                backgroundColor: AppColors.red500,
                textStyle: const TextStyle(
                  fontFamily: AppFonts.primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
                offset: const Offset(6, -6),
                child: Icon(active ? item.activeIcon : item.icon, size: _iconSize, color: color),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                child: active
                    ? Padding(
                        padding: const EdgeInsets.only(left: _labelGap),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxLabelWidth),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.white),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
