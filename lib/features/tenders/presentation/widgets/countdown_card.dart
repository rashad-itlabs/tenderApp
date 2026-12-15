import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/misc.dart';
import '../../domain/entities/tender.dart';

/// Son müraciətə qalan vaxt (hər 30 saniyədən bir yenilənir).
class CountdownCard extends StatefulWidget {
  const CountdownCard({super.key, required this.tender, required this.deadline});

  final Tender tender;
  final DateTime deadline;

  @override
  State<CountdownCard> createState() => _CountdownCardState();
}

class _CountdownCardState extends State<CountdownCard> {
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => setState(() => _now = DateTime.now()));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final t = widget.tender;
    final left = widget.deadline.difference(_now);
    final expired = t.statusAt(_now) == TenderStatus.expired;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.blue900, AppColors.blue700, AppColors.blue500],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: p.primaryShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.hourglass_bottom_rounded, size: 19, color: AppColors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.timeLeftTitle,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.white),
                ),
              ),
              Text(Formatters.dateTime(widget.deadline), style: const TextStyle(fontSize: 13, color: AppPalette.onHeaderMuted)),
            ],
          ),
          const SizedBox(height: 12),
          if (expired)
            Text(l10n.deadlinePassed, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.white))
          else
            Wrap(
              spacing: 18,
              children: [
                _Unit(value: '${left.inDays}', unit: l10n.unitDays),
                _Unit(value: Formatters.twoDigits(left.inHours % 24), unit: l10n.unitHours),
                _Unit(value: Formatters.twoDigits(left.inMinutes % 60), unit: l10n.unitMinutes),
              ],
            ),
          const SizedBox(height: 14),
          AppProgressBar(value: t.elapsedFraction(_now), onColor: true),
        ],
      ),
    );
  }
}

class _Unit extends StatelessWidget {
  const _Unit({required this.value, required this.unit});

  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: value,
        style: const TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: AppColors.white,
          letterSpacing: -1,
          height: 1.1,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        children: [
          TextSpan(
            text: ' $unit',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0, color: AppPalette.onHeaderMuted),
          ),
        ],
      ),
    );
  }
}
