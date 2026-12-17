import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/purchase_plan.dart';

/// İlin ayları, hər birində planlaşdırılanların sayı. Aya toxunanda siyahı ona görə
/// daralır, təkrar toxunanda şərt götürülür.
class MonthStrip extends StatefulWidget {
  const MonthStrip({super.key, required this.year, required this.months, required this.selected, required this.onSelected});

  final int year;
  final List<PlanMonth> months;

  /// Seçilmiş ay; `null` — bütün il.
  final int? selected;

  /// `null` — yalnız rəqəmlər (paketsiz hesab).
  final ValueChanged<int?>? onSelected;

  @override
  State<MonthStrip> createState() => _MonthStripState();
}

class _MonthStripState extends State<MonthStrip> {
  static const _minSlot = 50.0;
  static const _barArea = 44.0;

  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  /// Seçilmiş və ya hələ keçməmiş ilk aydan başlayır.
  double _start(double slot, double width) {
    final at = widget.months.indexWhere((m) => widget.selected == null ? !m.over : m.month == widget.selected);
    return (math.max(0, at) * slot).clamp(0, math.max(0, slot * widget.months.length - width)).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final peak = widget.months.fold(0, (m, e) => math.max(m, e.count));
    return LayoutBuilder(
      builder: (context, box) {
        final slot = math.max(_minSlot, box.maxWidth / widget.months.length);
        return SingleChildScrollView(
          controller: _scroll ??= ScrollController(initialScrollOffset: _start(slot, box.maxWidth)),
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final m in widget.months)
                SizedBox(
                  width: slot,
                  child: _Month(
                    month: m,
                    year: widget.year,
                    height: m.count == 0 ? 0 : math.max(3, _barArea * m.count / peak),
                    selected: m.month == widget.selected,
                    onTap: switch (widget.onSelected) {
                      final select? => () => select(m.month == widget.selected ? null : m.month),
                      null => null,
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Month extends StatelessWidget {
  const _Month({required this.month, required this.year, required this.height, required this.selected, required this.onTap});

  final PlanMonth month;
  final int year;
  final double height;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final date = DateTime(year, month.month);
    final locale = Localizations.localeOf(context).languageCode;
    final small = context.text.bodySmall?.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: selected ? p.primaryStrong : p.textSecondary,
    );
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: '${DateFormat('LLLL', locale).format(date)}: ${month.count}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? p.primarySoft : null,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              SizedBox(
                height: 16 + _MonthStripState._barArea,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(height: 14, child: Text(Formatters.amount(month.count), maxLines: 1, style: small)),
                    const SizedBox(height: 2),
                    Container(
                      width: 22,
                      height: height,
                      decoration: BoxDecoration(
                        // Keçmiş aylar solğundur: onların çoxu artıq elan olunub.
                        color: month.over && !selected ? p.primary.withValues(alpha: .35) : p.primary,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              Text(DateFormat('LLL', locale).format(date), maxLines: 1, style: small?.copyWith(color: selected ? null : p.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}
