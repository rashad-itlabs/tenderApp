import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/extensions/link_x.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../subscription/presentation/widgets/locked_view.dart';
import '../../../tenders/domain/entities/tender_contacts.dart';
import '../../../tenders/presentation/widgets/contacts_cards.dart';
import '../../domain/entities/contacts_directory.dart';
import '../bloc/opens/contact_opens_bloc.dart';
import '../contacts_labels.dart';

/// Sətri açır və şəxsləri pəncərədə göstərir.
void showContactSheet(BuildContext context, ContactRow row, {required int? limit}) {
  final opens = context.read<ContactOpensBloc>()..add(ContactOpenRequested(row));
  final router = GoRouter.of(context);
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => BlocProvider.value(
      value: opens,
      child: _ContactSheet(row: row, limit: limit, router: router),
    ),
  );
}

class _ContactSheet extends StatelessWidget {
  const _ContactSheet({required this.row, required this.limit, required this.router});

  final ContactRow row;
  final int? limit;

  /// Keçidlər pəncərə bağlanandan sonra, altındakı səhifədən açılır.
  final GoRouter router;

  void _leave(BuildContext context, String route) {
    Navigator.of(context).pop();
    router.push(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .85),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 14, AppSpacing.page, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    switch (row) {
                      OrganisationRow(:final name) => name,
                      PersonRow(:final organisation) => organisation,
                      BetweenRow() => l10n.contactsBetween,
                    },
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.headlineSmall,
                  ),
                  // Şəxsin sətrindəki rəqəmlər onun özünündür, pəncərədə isə bütün təşkilatdır.
                  if (row is! PersonRow) ...[
                    const SizedBox(height: 4),
                    Text(row.summary(l10n), style: context.text.bodySmall),
                  ],
                ],
              ),
            ),
            Flexible(
              child: BlocBuilder<ContactOpensBloc, ContactOpensState>(
                builder: (context, state) => switch (state.row == row ? state.result : null) {
                  null => const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: LoadingView()),
                  Err(:final failure) => LoadErrorView(
                      failure: failure,
                      onRetry: () => context.read<ContactOpensBloc>().add(ContactOpenRequested(row)),
                    ),
                  Ok(value: final answer) => ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 4, AppSpacing.page, 24),
                      children: switch (answer) {
                        ContactsRefused(:final refusal) => [
                            ContactsRefusalCard(
                              refusal: refusal,
                              flat: true,
                              onChoosePlan: () => _leave(context, AppRoutes.pricing),
                            ),
                          ],
                        ContactsOpened() => _people(context, answer, used: state.used),
                      },
                    ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _people(BuildContext context, ContactsOpened answer, {required int used}) {
    final l10n = context.l10n;
    return [
      ContactsCard(contacts: answer.contacts, flat: true, onOpen: (url) => context.openLink(url)),
      if (answer.organisations.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(l10n.contactsOrganisations(answer.organisations.join('; ')), style: context.text.bodySmall),
      ],
      if (answer.buyerKey case final key?) ...[
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: AppLink(label: l10n.contactsBuyerProfile, onTap: () => _leave(context, AppRoutes.buyer(key))),
        ),
      ],
      const SizedBox(height: 12),
      Text('${l10n.usedToday(used, limit)}. ${l10n.contactsSource}', style: context.text.bodySmall),
    ];
  }
}
