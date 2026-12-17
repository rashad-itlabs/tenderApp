import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../../tenders/presentation/tender_labels.dart';
import '../../domain/entities/intel.dart';
import '../../domain/entities/past_tender.dart';
import '../intel_labels.dart';
import 'intel_parts.dart';
import 'past_tender_card.dart';

/// Profilin baş kartı: ad, VÖEN və başqa yazılışlar.
class CompanyHead extends StatelessWidget {
  const CompanyHead({
    super.key,
    required this.icon,
    required this.name,
    required this.aliases,
    this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String name;
  final String? subtitle;
  final List<String> aliases;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBox(icon: icon, size: 44, iconSize: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: context.text.titleMedium),
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  SelectableText(subtitle!, style: context.text.bodySmall),
                ],
                if (aliases.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    context.l10n.aliasesNote(aliases.join('; ')),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
                ],
                if (trailing != null) ...[const SizedBox(height: 10), trailing!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kateqoriyalar üzrə bölgü: zolaq tenderlərin sayı, izah isə məbləğdir.
class CategorySection extends StatelessWidget {
  const CategorySection({super.key, required this.title, required this.rows, this.onTap});

  final String title;
  final List<IntelShare> rows;
  final ValueChanged<CategoryCode>? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IntelSection(
      title: title,
      child: BarList(
        rows: [
          for (final c in rows)
            BarRow(
              label: c.category?.label(l10n) ?? c.label,
              value: Formatters.amount(c.count),
              weight: c.count.toDouble(),
              note: [
                l10n.compactMoney(c.amount),
                if (c.diffPct != null) '${l10n.kpiVsEstimate}: ${diffText(c.diffPct)}',
              ].join(' · '),
              onTap: onTap == null || c.category == null ? null : () => onTap!(c.category!),
            ),
        ],
      ),
    );
  }
}

/// Son nəticələr və hamısına keçid.
class RecentSection extends StatelessWidget {
  const RecentSection({super.key, required this.title, required this.tenders, required this.onAll});

  final String title;
  final List<PastTender> tenders;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: title, action: context.l10n.showAll, onAction: onAll),
          for (final (i, t) in tenders.indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            PastTenderCard(tender: t),
          ],
        ],
      );
}
