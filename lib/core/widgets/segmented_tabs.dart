import 'package:flutter/material.dart';

import '../extensions/context_x.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_palette.dart';

class SegmentItem {
  const SegmentItem(this.label, {this.badge, this.trailing});

  final String label;
  final int? badge;
  final Widget? trailing;
}

/// Hap formalı seqmentli seçici.
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
    this.onHeader = false,
  });

  final List<SegmentItem> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool onHeader;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final selectedBg = onHeader || !context.isDark ? AppColors.white : const Color(0xFF24324F);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: onHeader ? AppPalette.glass : p.surfaceMuted,
        borderRadius: AppRadius.pillAll,
        border: onHeader ? Border.all(color: AppPalette.glassBorder) : null,
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  height: 38,
                  decoration: i == selectedIndex
                      ? BoxDecoration(
                          color: selectedBg,
                          borderRadius: AppRadius.pillAll,
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .1), blurRadius: 4, offset: const Offset(0, 1))],
                        )
                      : null,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          items[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: i == selectedIndex
                                ? (onHeader ? AppColors.blue700 : p.textPrimary)
                                : (onHeader ? AppPalette.onHeaderMuted : p.textMuted),
                          ),
                        ),
                      ),
                      if (items[i].badge != null && items[i].badge! > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                          decoration: BoxDecoration(
                            color: onHeader ? AppColors.blue700 : p.primary,
                            borderRadius: AppRadius.pillAll,
                          ),
                          child: Text(
                            '${items[i].badge}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.white),
                          ),
                        ),
                      ],
                      if (items[i].trailing != null) ...[const SizedBox(width: 6), items[i].trailing!],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
