import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show toBeginningOfSentenceCase;

import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/misc.dart';

class ChartColumn {
  const ChartColumn({
    required this.value,
    required this.axisLabel,
    required this.title,
    required this.detail,
    this.partial = false,
  });

  final double value;
  final String axisLabel;

  /// Seçiləndə göstərilən dövr və rəqəmlər.
  final String title;
  final String detail;

  /// Natamam dövr solğun çəkilir.
  final bool partial;
}

/// Bir göstəricili sütun qrafiki. Sütuna toxunanda rəqəmi yuxarıda görünür;
/// sığmayanda üfüqi sürüşür və ən son dövrdən başlayır.
class ColumnChart extends StatefulWidget {
  const ColumnChart({super.key, required this.columns, this.formatTick = _plain, this.wholeTicks = true, this.initialIndex});

  final List<ChartColumn> columns;
  final String Function(double value) formatTick;

  /// Say göstəricisində oxda kəsr olmasın.
  final bool wholeTicks;

  /// Verilməyibsə, ən son sütun.
  final int? initialIndex;

  static String _plain(double v) => v.round().toString();

  @override
  State<ColumnChart> createState() => _ColumnChartState();
}

class _ColumnChartState extends State<ColumnChart> {
  static const _height = 168.0;
  static const _minSlot = 13.0;

  late int _selected = _initial;

  int get _initial => widget.initialIndex ?? widget.columns.length - 1;

  @override
  void didUpdateWidget(ColumnChart old) {
    super.didUpdateWidget(old);
    if (old.columns.length != widget.columns.length || _selected >= widget.columns.length) _selected = _initial;
  }

  void _select(double x, double slot) {
    final i = (x / slot).floor().clamp(0, widget.columns.length - 1);
    if (i != _selected) setState(() => _selected = i);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.columns.isEmpty) return const SizedBox.shrink();
    final p = context.palette;
    final ticks = niceTicks(widget.columns.map((c) => c.value).reduce(math.max), whole: widget.wholeTicks);
    final tickStyle = context.text.bodySmall!.copyWith(fontSize: 10.5, color: p.textMuted);
    final current = widget.columns[_selected];
    final detail = current.partial ? '${current.detail} · ${context.l10n.chartPartial}' : current.detail;

    return Semantics(
      container: true,
      label: '${current.title}: $detail',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            toBeginningOfSentenceCase(current.title, Localizations.localeOf(context).languageCode),
            style: context.text.titleSmall,
          ),
          Text(detail, style: context.text.bodySmall?.copyWith(color: p.textSecondary)),
          const SizedBox(height: 14),
          SizedBox(
            height: _height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AxisLabels(ticks: ticks, format: widget.formatTick, style: tickStyle),
                const SizedBox(width: 8),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final slot = math.max(_minSlot, box.maxWidth / widget.columns.length);
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapDown: (d) => _select(d.localPosition.dx, slot),
                          child: CustomPaint(
                            size: Size(slot * widget.columns.length, _height),
                            painter: _ColumnsPainter(
                              columns: widget.columns,
                              selected: _selected,
                              ticks: ticks,
                              slot: slot,
                              bar: p.primary,
                              band: p.surfaceMuted,
                              grid: p.divider,
                              labelStyle: tickStyle,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 0-dan [max]-ı örtən yuvarlaq bölgülər: 0, 200, 400, 600.
List<double> niceTicks(double max, {bool whole = true}) {
  if (max <= 0) return const [0, 1];
  final raw = max / 3;
  final magnitude = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  var step = [1, 2, 5, 10].map((m) => m * magnitude).firstWhere((s) => s >= raw, orElse: () => 10 * magnitude);
  if (whole) step = math.max(1, step);
  return [for (var i = 0; i <= (max / step - 1e-9).ceil(); i++) i * step];
}

const _labelArea = 20.0;

class _AxisLabels extends StatelessWidget {
  const _AxisLabels({required this.ticks, required this.format, required this.style});

  final List<double> ticks;
  final String Function(double value) format;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    const plot = _ColumnChartState._height - _labelArea;
    return SizedBox(
      height: _ColumnChartState._height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Sütunun eni ən uzun rəqəmə görədir.
          Opacity(opacity: 0, child: Text(format(ticks.last), style: style)),
          for (final t in ticks)
            Positioned(
              right: 0,
              top: plot * (1 - t / ticks.last) - 7,
              child: Text(format(t), style: style.copyWith(height: 14 / style.fontSize!)),
            ),
        ],
      ),
    );
  }
}

class _ColumnsPainter extends CustomPainter {
  const _ColumnsPainter({
    required this.columns,
    required this.selected,
    required this.ticks,
    required this.slot,
    required this.bar,
    required this.band,
    required this.grid,
    required this.labelStyle,
  });

  final List<ChartColumn> columns;
  final int selected;
  final List<double> ticks;
  final double slot;
  final Color bar;
  final Color band;
  final Color grid;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = size.height - _labelArea;

    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(slot * selected, 0, slot, plot), const Radius.circular(4)),
      Paint()..color = band,
    );
    final line = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final t in ticks) {
      final y = plot * (1 - t / ticks.last);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }

    final width = math.min(24.0, math.max(3.0, slot * .7));
    for (final (i, c) in columns.indexed) {
      if (c.value <= 0) continue;
      final height = math.max(2.0, plot * c.value / ticks.last);
      final radius = Radius.circular(math.min(4, width / 2));
      canvas.drawRRect(
        RRect.fromLTRBAndCorners(
          slot * (i + .5) - width / 2,
          plot - height,
          slot * (i + .5) + width / 2,
          plot,
          topLeft: radius,
          topRight: radius,
        ),
        Paint()..color = c.partial ? bar.withValues(alpha: .45) : bar,
      );
    }
    _paintLabels(canvas, size, plot);
  }

  /// Yazılar üst-üstə düşməsin deyə, sondan başlayaraq hər neçə sütundan bir.
  void _paintLabels(Canvas canvas, Size size, double plot) {
    final painters = [
      for (final c in columns)
        TextPainter(text: TextSpan(text: c.axisLabel, style: labelStyle), textDirection: TextDirection.ltr)..layout(),
    ];
    final widest = painters.map((t) => t.width).reduce(math.max);
    final step = math.max(1, ((widest + 8) / slot).ceil());
    for (var i = columns.length - 1; i >= 0; i -= step) {
      final x = (slot * (i + .5) - painters[i].width / 2).clamp(0.0, math.max<double>(0, size.width - painters[i].width));
      painters[i].paint(canvas, Offset(x, plot + 6));
    }
    for (final t in painters) {
      t.dispose();
    }
  }

  @override
  bool shouldRepaint(_ColumnsPainter old) =>
      old.columns != columns || old.selected != selected || old.slot != slot || old.bar != bar;
}

/// Qrafikin bütün rəqəmləri siyahı şəklində, yenidən köhnəyə.
void showChartTable(BuildContext context, {required String title, required List<ChartColumn> columns, bool newestFirst = true}) {
  final rows = newestFirst ? columns.reversed.toList() : columns;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (context) => FractionallySizedBox(
      heightFactor: .8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHandle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 14, AppSpacing.page, 8),
            child: Text(title, style: context.text.headlineSmall),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 4, AppSpacing.page, 32),
              itemCount: rows.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  children: [
                    Expanded(child: Text(rows[i].title, style: context.text.titleSmall?.copyWith(fontSize: 14))),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        rows[i].partial ? '${rows[i].detail} · ${context.l10n.chartPartial}' : rows[i].detail,
                        textAlign: TextAlign.end,
                        style: context.text.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
