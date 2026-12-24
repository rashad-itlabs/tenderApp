import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/analytics/app_events.dart';
import '../../../../core/analytics/on_shown.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/misc.dart';
import '../../domain/entities/tender_contacts.dart';

/// Açılmış əlaqədar şəxslər.
class ContactsCard extends StatelessWidget {
  const ContactsCard({super.key, required this.contacts, required this.onOpen, this.flat = false});

  final List<TenderContact> contacts;
  final ValueChanged<String> onOpen;

  /// Aşağıdan açılan pəncərədə: kölgəsiz, fərqli fonda.
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppCard(
      padding: EdgeInsets.zero,
      color: flat ? p.inputFill : null,
      shadow: flat ? const [] : null,
      child: Column(
        children: [
          for (final (i, contact) in contacts.indexed) ...[
            if (i > 0) Divider(color: p.divider, height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
              child: Row(
                children: [
                  const IconBox(icon: Icons.person_outline_rounded, size: 44, iconSize: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(contact.name, style: context.text.titleSmall),
                        if (_lines(context, contact) case final lines when lines.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(lines.join('\n'), style: context.text.bodySmall),
                        ],
                      ],
                    ),
                  ),
                  if (contact.email case final email?)
                    IconButton(
                      icon: Icon(Icons.mail_outline_rounded, color: p.primary),
                      tooltip: email,
                      onPressed: () => onOpen('mailto:$email'),
                    ),
                  if (contact.phone case final phone?)
                    IconButton(
                      icon: Icon(Icons.call_outlined, color: p.primary),
                      tooltip: contact.phoneLabel ?? phone,
                      onPressed: () => onOpen('tel:${phone.replaceAll(RegExp(r'[^\d+]'), '')}'),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static List<String> _lines(BuildContext context, TenderContact contact) => [
        ?contact.position,
        if (contact.phoneLabel ?? contact.phone case final phone?)
          [phone, if (contact.phoneExt case final ext?) context.l10n.phoneExtension(ext)].join(', '),
        ?contact.phoneNote,
        ?contact.email,
        if (contact.tenders > 0)
          [
            context.l10n.tenderCount(contact.tenders),
            if (contact.lastTender case final last?) context.l10n.contactsLastSeen(last),
          ].join(', '),
      ];
}

/// Şəxslərin sayı və "Əlaqələri aç" düyməsi.
class HiddenContactsCard extends StatelessWidget {
  const HiddenContactsCard({super.key, required this.hidden, required this.loading, required this.onOpen});

  final HiddenContacts hidden;
  final bool loading;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _AskCard(
      icon: Icons.people_outline_rounded,
      title: l10n.contactsPeople(hidden.people),
      body: hidden.opened
          ? l10n.contactsOpenedToday
          : [l10n.contactsHint, if (hidden.left case final left?) l10n.contactsLeft(left)].join(' '),
      action: AppButton(
        label: hidden.opened ? l10n.contactsView : l10n.contactsOpen,
        size: AppButtonSize.medium,
        loading: loading,
        onPressed: onOpen,
      ),
    );
  }
}

/// Əlaqələr açılmır: paket lazımdır və ya günlük limit bitib.
class ContactsRefusalCard extends StatelessWidget {
  const ContactsRefusalCard({super.key, required this.refusal, this.onChoosePlan, this.flat = false});

  final ContactsRefusal refusal;

  /// Verilməyibsə, tariflər bu səhifənin üstündə açılır.
  final VoidCallback? onChoosePlan;

  /// [ContactsCard.flat]
  final bool flat;

  @override
  Widget build(BuildContext context) {
    return OnShown(
      // Paket lazımdırsa, "paketinizdə yoxdur"; qalan hallarda günün həddi.
      onShown: () => appEvents?.stop(refusal.needsPlan ? StopWhat.contacts : StopWhat.limit),
      child: _AskCard(
        icon: Icons.lock_outline_rounded,
        title: refusal.message,
        body: refusal.note,
        flat: flat,
        action: refusal.needsPlan
            ? AppButton(
                label: context.l10n.choosePlan,
                size: AppButtonSize.medium,
                trailing: Icons.arrow_forward_rounded,
                onPressed: onChoosePlan ?? () => context.push(AppRoutes.pricing),
              )
            : null,
      ),
    );
  }
}

class _AskCard extends StatelessWidget {
  const _AskCard({required this.icon, required this.title, this.body, this.action, this.flat = false});

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      color: flat ? context.palette.inputFill : null,
      shadow: flat ? const [] : null,
      child: Column(
        children: [
          Row(
            children: [
              IconBox(icon: icon, size: 44, iconSize: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.text.titleSmall),
                    if (body case final body?) ...[
                      const SizedBox(height: 2),
                      Text(body, style: context.text.bodySmall),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (action case final action?) ...[const SizedBox(height: 14), action],
        ],
      ),
    );
  }
}
