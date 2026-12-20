import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../intel/presentation/widgets/party_row.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../../tenders/presentation/tender_labels.dart';
import '../../domain/entities/contacts_directory.dart';
import '../contacts_labels.dart';

/// Təşkilat, şəxs və ya vasitəçi. Açılma limitdən sayıldığı üçün kartın özü deyil, yalnız düyməsi basılır.
class ContactRowCard extends StatelessWidget {
  const ContactRowCard({super.key, required this.row, required this.opened, required this.onOpen});

  final ContactRow row;
  final bool opened;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final row = this.row;
    final (title, organisation, details) = switch (row) {
      OrganisationRow(:final name, :final voen, :final category) => (
          name,
          null,
          [if (voen != null) l10n.voenLabel(voen), ?_category(context, category)],
        ),
      PersonRow(:final name, :final position, :final organisation, :final category) => (
          name ?? position ?? l10n.contactsNoPosition,
          organisation,
          [if (name != null) ?position, ?_category(context, category)],
        ),
      BetweenRow(:final position, :final organisations) => (
          position ?? l10n.contactsNoPosition,
          organisations,
          const <String>[],
        ),
    };
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(title, maxLines: 3, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
              ),
              if (opened) ...[
                const SizedBox(width: 10),
                StatusBadge(label: l10n.contactsOpenedBadge, icon: Icons.check_rounded),
              ],
            ],
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(details.join(' · '), style: context.text.bodySmall),
          ],
          if (organisation != null) ...[
            const SizedBox(height: 2),
            PartyRow(icon: Icons.apartment_rounded, name: organisation),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.summary(l10n),
                      style: context.text.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: context.palette.textSecondary,
                      ),
                    ),
                    if (row.lastTender case final last?)
                      Text(l10n.contactsLastTender(Formatters.date(last)), style: context.text.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AppButton(
                label: opened ? l10n.contactsView : (row is OrganisationRow ? l10n.contactsOpen : l10n.contactsOpenOne),
                size: AppButtonSize.medium,
                variant: opened ? AppButtonVariant.secondary : AppButtonVariant.primary,
                expand: false,
                onPressed: onOpen,
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String? _category(BuildContext context, CategoryCode? code) => code?.label(context.l10n);
}
