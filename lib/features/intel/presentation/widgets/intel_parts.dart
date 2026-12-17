import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../../../core/theme/app_palette.dart';
import '../../domain/entities/intel.dart';
import '../intel_labels.dart';
import 'column_chart.dart';

/// Dövr seçimi (başlıqda). Paketsiz hesabda yalnız son günlər açıqdır, qalanı paketlərə aparır.
class PeriodTabs extends StatelessWidget {
  const PeriodTabs({super.key, required this.access, required this.period, required this.onChanged});

  /// Cavab gələnə qədər `null`.
  final IntelAccess? access;
  final IntelPeriod period;
  final ValueChanged<IntelPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final access = this.access;
    if (access != null && !access.paid) {
      const lock = Icon(Icons.lock_outline_rounded, size: 14, color: AppPalette.onHeaderMuted);
      return SegmentedTabs(
        onHeader: true,
        selectedIndex: 0,
        onChanged: (i) => i == 0 ? null : context.push(AppRoutes.pricing),
        items: [
          SegmentItem(l10n.periodFree(access.freeDays)),
          SegmentItem(l10n.periodYear, trailing: lock),
          SegmentItem(l10n.periodAll, trailing: lock),
        ],
      );
    }
    return SegmentedTabs(
      onHeader: true,
      selectedIndex: period.index,
      onChanged: (i) => i == period.index ? null : onChanged(IntelPeriod.values[i]),
      items: [for (final v in IntelPeriod.values) SegmentItem(v.label(l10n))],
    );
  }
}

/// Paketsiz hesaba: nəticələrin niyə az olduğu.
class FreeNote extends StatelessWidget {
  const FreeNote({super.key, required this.access, this.text});

  final IntelAccess access;

  /// Verilməyibsə, yalnız son günlərin göründüyü yazılır.
  final String? text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconBox(icon: Icons.lock_clock_outlined, tone: IconTone.warning, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text ?? context.l10n.intelFreeNote(access.freeDays), style: context.text.bodySmall),
                AppLink(label: context.l10n.choosePlan, onTap: () => context.push(AppRoutes.pricing)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Yalnız bir şirkət və ya təşkilat göstərilir; toxunanda şərt götürülür.
class CompanyCondition extends StatelessWidget {
  const CompanyCondition({super.key, required this.name, required this.onRemove});

  final String name;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
          ),
          const SizedBox(width: 10),
          AppChip(dense: true, label: context.l10n.commonClear, icon: Icons.close_rounded, onTap: onRemove),
        ],
      );
}

class Kpi {
  const Kpi(this.label, this.value, {this.note, this.color});

  final String label;
  final String value;
  final String? note;
  final Color? color;
}

/// Göstərici kartları, iki sütunda.
class KpiGrid extends StatelessWidget {
  const KpiGrid({super.key, required this.items});

  final List<Kpi> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _KpiCard(items[i])),
                const SizedBox(width: 10),
                Expanded(child: i + 1 < items.length ? _KpiCard(items[i + 1]) : const SizedBox.shrink()),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard(this.kpi);

  final Kpi kpi;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(kpi.label, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(kpi.value, maxLines: 1, style: context.text.titleLarge?.copyWith(color: kpi.color)),
          ),
          if (kpi.note != null) ...[
            const SizedBox(height: 3),
            Text(kpi.note!, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.bodySmall?.copyWith(fontSize: 11.5)),
          ],
        ],
      ),
    );
  }
}

/// Smetadan fərqin rəngi: ucuz — yaşıl, baha — qırmızı.
Color? diffColor(BuildContext context, double? diff) {
  if (diff == null || diffText(diff) == '0%') return null;
  return diff < 0 ? context.palette.success : context.palette.danger;
}

/// Başlığı olan kart.
class IntelSection extends StatelessWidget {
  const IntelSection({
    super.key,
    required this.title,
    required this.child,
    this.hint,
    this.action,
    this.onAction,
  });

  final String title;
  final String? hint;
  final String? action;
  final VoidCallback? onAction;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title, action: action, onAction: onAction),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hint != null) ...[Text(hint!, style: context.text.bodySmall), const SizedBox(height: 12)],
              child,
            ],
          ),
        ),
      ],
    );
  }
}

/// Sütun qrafiki olan bölmə; rəqəmlər cədvəl kimi də açılır.
class ChartSection extends StatelessWidget {
  const ChartSection({
    super.key,
    required this.title,
    required this.columns,
    this.hint,
    this.formatTick,
    this.initialIndex,
    this.newestFirst = true,
  });

  final String title;
  final String? hint;
  final List<ChartColumn> columns;

  /// Verilməyibsə, göstərici tam ədəddir.
  final String Function(double value)? formatTick;
  final int? initialIndex;
  final bool newestFirst;

  @override
  Widget build(BuildContext context) {
    return IntelSection(
      title: title,
      hint: hint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          formatTick == null
              ? ColumnChart(columns: columns, initialIndex: initialIndex)
              : ColumnChart(columns: columns, formatTick: formatTick!, wholeTicks: false, initialIndex: initialIndex),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: AppLink(
              label: context.l10n.chartTable,
              onTap: () => showChartTable(context, title: title, columns: columns, newestFirst: newestFirst),
            ),
          ),
        ],
      ),
    );
  }
}

/// Zaman sütunları: say hündürlükdə, məbləğ isə seçilmiş sütunun izahındadır.
List<ChartColumn> timeColumns(
  BuildContext context,
  List<TimePoint> points, {
  required String Function(int count) countLabel,
  TimeGrain grain = TimeGrain.month,
}) {
  final l10n = context.l10n;
  final locale = Localizations.localeOf(context).languageCode;
  return [
    for (final t in points)
      ChartColumn(
        value: t.count.toDouble(),
        axisLabel: grain.axisLabel(t.start, locale),
        title: grain.fullLabel(t.start, locale),
        detail: t.amount > 0 ? '${countLabel(t.count)} · ${l10n.compactMoney(t.amount)}' : countLabel(t.count),
        partial: t.partial,
      ),
  ];
}

class BarRow {
  const BarRow({required this.label, required this.value, required this.weight, this.note, this.onTap});

  final String label;
  final String value;

  /// Zolağın uzunluğu ən böyük sətrə nisbətdədir.
  final double weight;
  final String? note;
  final VoidCallback? onTap;
}

/// Üfüqi zolaqlı bölgü.
class BarList extends StatelessWidget {
  const BarList({super.key, required this.rows});

  final List<BarRow> rows;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final peak = rows.fold(0.0, (m, r) => math.max(m, r.weight));
    return Column(
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: 6),
          InkWell(
            onTap: row.onTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          row.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleSmall?.copyWith(
                            fontSize: 13.5,
                            height: 1.3,
                            color: row.onTap == null ? null : p.primaryStrong,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(row.value, style: context.text.titleSmall?.copyWith(fontSize: 13.5, height: 1.3)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  AppProgressBar(value: peak > 0 ? row.weight / peak : 0),
                  if (row.note != null) ...[
                    const SizedBox(height: 4),
                    Text(row.note!, style: context.text.bodySmall?.copyWith(fontSize: 12)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Məlumatın mənbəyi (səhifənin sonunda).
class SourceNote extends StatelessWidget {
  const SourceNote({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Text(context.l10n.intelSource, textAlign: TextAlign.center, style: context.text.bodySmall),
      );
}
