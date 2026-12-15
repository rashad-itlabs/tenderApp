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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < items.length; i++)
                _NavButton(item: items[i], active: i == currentIndex, onTap: () => onTap(i)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.active, required this.onTap});

  final NavItem item;
  final bool active;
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
          padding: EdgeInsets.symmetric(horizontal: active ? 15 : 12),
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
                child: Icon(active ? item.activeIcon : item.icon, size: 24, color: color),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                child: active
                    ? Padding(
                        padding: const EdgeInsets.only(left: 7),
                        child: Text(
                          item.label,
                          maxLines: 1,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.white),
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
