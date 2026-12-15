import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../domain/entities/tender_category.dart';
import '../tender_labels.dart';

/// Kateqoriya nişanı: ikon + ad, yumşaq mavi fonda.
class CategoryTag extends StatelessWidget {
  const CategoryTag({super.key, required this.code});

  final CategoryCode code;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: p.primarySoft, borderRadius: AppRadius.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(code.icon, size: 15, color: p.primaryStrong),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              code.label(context.l10n),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.primaryStrong),
            ),
          ),
        ],
      ),
    );
  }
}

/// Neytral nişan (məs. satınalma növü).
class NeutralTag extends StatelessWidget {
  const NeutralTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: p.surfaceMuted, borderRadius: AppRadius.pillAll),
      child: Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.textSecondary)),
    );
  }
}
