import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/glass_icon_button.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/presentation/bloc/auth/auth_bloc.dart';
import '../../../subscription/presentation/widgets/locked_view.dart';
import '../../domain/entities/help_request.dart';
import '../../domain/entities/tender.dart';
import '../bloc/saved/saved_tenders_bloc.dart';
import '../bloc/tender_detail/tender_detail_bloc.dart';
import '../tender_labels.dart';
import '../widgets/category_tag.dart';
import '../widgets/countdown_card.dart';
import '../widgets/help_request_sheet.dart';
import '../widgets/tender_card.dart';

class TenderDetailPage extends StatelessWidget {
  const TenderDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TenderDetailBloc>(param1: id)..add(const TenderDetailStarted()),
      child: MultiBlocListener(
        listeners: [
          BlocListener<TenderDetailBloc, TenderDetailState>(
            listenWhen: (prev, curr) => curr.followNotice != null && prev.followNotice != curr.followNotice,
            listener: (context, state) {
              final on = state.followNotice!.value;
              context.showSnack(
                on ? context.l10n.followOn : context.l10n.followOff,
                tone: on ? SnackTone.success : SnackTone.info,
              );
              // Xatırlatma tenderi seçilmişlərə də əlavə edir.
              context.read<SavedTendersBloc>().add(const SavedTendersStarted());
            },
          ),
          BlocListener<TenderDetailBloc, TenderDetailState>(
            listenWhen: (prev, curr) => curr.helpSent != null && prev.helpSent != curr.helpSent,
            listener: (context, _) => context.showSnack(context.l10n.helpSent, tone: SnackTone.success),
          ),
          BlocListener<SavedTendersBloc, SavedTendersState>(
            // İlk yüklənmə istifadəçinin əməliyyatı deyil.
            listenWhen: (prev, curr) => prev.status == LoadStatus.success && prev.isSaved(id) != curr.isSaved(id),
            listener: (context, state) =>
                context.read<TenderDetailBloc>().add(TenderDetailSavedChanged(saved: state.isSaved(id))),
          ),
          BlocListener<TenderDetailBloc, TenderDetailState>(
            listenWhen: (prev, curr) => curr.actionFailure != null && prev.actionFailure != curr.actionFailure,
            listener: (context, state) =>
                context.showSnack(state.actionFailure!.value.localize(context.l10n), tone: SnackTone.error),
          ),
        ],
        child: _DetailView(id: id),
      ),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.id});

  final String id;

  static String _link(Tender tender) => tender.sourceUrl ?? '${ApiConfig.baseUrl}/tender/${tender.id}';

  Future<void> _open(BuildContext context, String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) context.showSnack(context.l10n.commonError, tone: SnackTone.error);
  }

  Future<void> _share(BuildContext context, Tender tender) async {
    await Clipboard.setData(ClipboardData(text: _link(tender)));
    if (context.mounted) context.showSnack(context.l10n.commonLinkCopied, tone: SnackTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<TenderDetailBloc, TenderDetailState>(
      builder: (context, state) {
        final tender = state.tender;
        return Scaffold(
          extendBody: true,
          body: Column(
            children: [
              GradientHeader(
                padding: const EdgeInsets.only(bottom: 14),
                child: HeaderAppBar(
                  title: l10n.tenderNumber(id),
                  actions: [
                    if (tender != null) ...[
                      _SaveAction(tender: tender),
                      GlassIconButton(
                        icon: Icons.ios_share_rounded,
                        tooltip: l10n.commonLinkCopied,
                        onTap: () => _share(context, tender),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: switch (state.status) {
                  LoadStatus.initial || LoadStatus.loading => const LoadingView(),
                  LoadStatus.failure => state.failure!.code == FailureCode.notFound
                      ? ErrorView(message: l10n.tenderNotFound)
                      : FailureView(
                          failure: state.failure!,
                          onRetry: () => context.read<TenderDetailBloc>().add(const TenderDetailStarted()),
                        ),
                  LoadStatus.success => _Content(
                      tender: tender!,
                      onOpen: (url) => _open(context, url),
                      helpSending: state.helpStatus.isSubmitting,
                    ),
                },
              ),
            ],
          ),
          bottomNavigationBar: tender == null
              ? null
              : BottomActionBar(
                  child: Row(
                    children: [
                      _FollowButton(
                        followed: state.followed,
                        onTap: () => context.read<TenderDetailBloc>().add(const TenderDetailFollowToggled()),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          label: tender.isPrivate ? l10n.openSource : l10n.openOnPortal,
                          trailing: Icons.open_in_new_rounded,
                          onPressed: () => _open(context, _link(tender)),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _SaveAction extends StatelessWidget {
  const _SaveAction({required this.tender});

  final Tender tender;

  @override
  Widget build(BuildContext context) {
    final saved = context.select<SavedTendersBloc, bool>((b) => b.state.isSaved(tender.id));
    return GlassIconButton(
      icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
      tooltip: context.l10n.navSaved,
      onTap: () => toggleSavedTender(context, tender),
    );
  }
}

class _FollowButton extends StatelessWidget {
  const _FollowButton({required this.followed, required this.onTap});

  final bool followed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: followed ? p.primarySoft : p.surfaceMuted,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: 52,
          child: Icon(
            followed ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
            color: followed ? p.primary : p.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.tender, required this.onOpen, required this.helpSending});

  final Tender tender;
  final ValueChanged<String> onOpen;
  final bool helpSending;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final status = tender.statusAt(DateTime.now());

    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 16, AppSpacing.page, 120),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CategoryTag(code: tender.category),
            NeutralTag(label: tender.typeLabel(l10n)),
            StatusBadge(label: status.label(l10n), tone: status.tone, live: status == TenderStatus.active),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          tender.titleFor(Localizations.localeOf(context).languageCode),
          style: context.text.headlineSmall?.copyWith(fontSize: 20, height: 1.3),
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: p.surfaceMuted, borderRadius: BorderRadius.circular(14)),
                child: Text(
                  Formatters.abbreviation(tender.organization),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: p.textSecondary),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tender.organization, style: context.text.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(
                      [l10n.procuringEntity, ?tender.location].join(' · '),
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (tender.deadline case final deadline?) ...[
          CountdownCard(tender: tender, deadline: deadline),
          const SizedBox(height: 14),
        ],
        Row(
          children: [
            _InfoTile(
              label: l10n.estimatedBudget,
              value: tender.hasBudget ? Formatters.money(tender.budget!) : l10n.budgetUnknown,
              color: tender.hasBudget ? p.success : p.textMuted,
            ),
            const SizedBox(width: 12),
            _InfoTile(label: l10n.procurementType, value: tender.typeLabel(l10n)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _InfoTile(
              label: l10n.publishedAt,
              value: tender.publishedAt == null ? '—' : Formatters.dateTime(tender.publishedAt!),
            ),
            const SizedBox(width: 12),
            _InfoTile(
              label: l10n.openingAt,
              value: tender.openingAt == null ? '—' : Formatters.dateTime(tender.openingAt!),
            ),
          ],
        ),
        if (_facts(l10n) case final facts when facts.isNotEmpty) ...[
          const SizedBox(height: 12),
          _FactsCard(facts: facts),
        ],
        if (tender.description case final description?) ...[
          SectionHeader(title: l10n.tenderDescription),
          _DescriptionCard(text: description, credit: tender.sourceCredit),
        ],
        if (tender.lots.isNotEmpty) ...[
          SectionHeader(title: l10n.lotsTitle, action: '${tender.lotCount}'),
          _LotsCard(lots: tender.lots, total: tender.lotCount),
        ],
        if (tender.documents.isNotEmpty) ...[
          SectionHeader(title: l10n.documents, action: l10n.filesCount(tender.documents.length)),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < tender.documents.length; i++) ...[
                  if (i > 0) Divider(color: p.divider, height: 1),
                  _DocumentRow(document: tender.documents[i], onTap: () => onOpen(tender.documents[i].url)),
                ],
              ],
            ),
          ),
        ],
        if (tender.contacts.isNotEmpty) ...[
          SectionHeader(title: l10n.contactsTitle),
          _ContactsCard(contacts: tender.contacts, onOpen: onOpen),
        ],
        const SizedBox(height: 20),
        AppButton(
          label: l10n.helpButton,
          variant: AppButtonVariant.secondary,
          leading: Icons.support_agent_rounded,
          loading: helpSending,
          onPressed: () => _requestHelp(context),
        ),
      ],
    );
  }

  List<(String, String)> _facts(AppLocalizations l10n) => [
        if (tender.documentNumber case final number?) (l10n.documentNumber, number),
        if (tender.voen case final voen?) (l10n.fieldVoen, voen),
        if (tender.viewFee case final fee?) (l10n.viewFee, _money(fee)),
        if (tender.participationFee case final fee?) (l10n.participationFee, _money(fee)),
      ];

  static String _money(double value) => '${Formatters.amount2(value)} ₼';

  Future<void> _requestHelp(BuildContext context) async {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) return;
    final bloc = context.read<TenderDetailBloc>();
    final note = await showHelpRequestSheet(context, phone: user.phone, email: user.email);
    if (note == null || bloc.isClosed) return;
    bloc.add(
      TenderDetailHelpRequested(
        HelpRequest(
          tenderId: tender.id,
          fullName: user.fullName,
          companyName: user.companyName,
          email: user.email,
          phone: user.phone,
          note: note,
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(14, 13, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: context.text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: context.text.titleSmall?.copyWith(fontSize: 15.5, fontWeight: FontWeight.w800, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({required this.document, required this.onTap});

  final TenderDocument document;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (icon, tone) = switch (document.extension) {
      'PDF' => (Icons.picture_as_pdf_rounded, IconTone.danger),
      'XLS' || 'XLSX' => (Icons.table_chart_rounded, IconTone.success),
      'ZIP' || 'RAR' => (Icons.folder_zip_rounded, IconTone.warning),
      _ => (Icons.description_rounded, IconTone.primary),
    };
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        child: Row(
          children: [
            IconBox(icon: icon, tone: tone, size: 46, iconSize: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(document.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
                  const SizedBox(height: 2),
                  if ([?document.sizeLabel, if (document.extension.isNotEmpty) document.extension] case final info
                      when info.isNotEmpty)
                    Text(info.join(' · '), style: context.text.bodySmall),
                ],
              ),
            ),
            Icon(Icons.download_rounded, color: p.primary),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}

/// Etiket — dəyər sətirləri.
class _FactsCard extends StatelessWidget {
  const _FactsCard({required this.facts});

  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, (label, value)) in facts.indexed) ...[
            if (i > 0) Divider(color: context.palette.divider, height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Text(label, style: context.text.bodyMedium),
                  const SizedBox(width: 12),
                  Expanded(child: SelectableText(value, textAlign: TextAlign.end, style: context.text.titleSmall)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Uzun mətn əvvəlcə qısaldılmış göstərilir.
class _DescriptionCard extends StatefulWidget {
  const _DescriptionCard({required this.text, this.credit});

  final String text;
  final String? credit;

  @override
  State<_DescriptionCard> createState() => _DescriptionCardState();
}

class _DescriptionCardState extends State<_DescriptionCard> {
  static const _collapsedLines = 8;

  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = context.text.bodyMedium?.copyWith(height: 1.5);
    return AppCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final painter = TextPainter(
            text: TextSpan(text: widget.text, style: style),
            maxLines: _collapsedLines,
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: constraints.maxWidth);
          final overflows = painter.didExceedMaxLines;
          painter.dispose();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.text,
                style: style,
                maxLines: _expanded ? null : _collapsedLines,
                overflow: _expanded ? null : TextOverflow.ellipsis,
              ),
              if (overflows) ...[
                const SizedBox(height: 10),
                AppLink(
                  label: _expanded ? l10n.showLess : l10n.showMore,
                  onTap: () => setState(() => _expanded = !_expanded),
                ),
              ],
              if (widget.credit case final credit?) ...[
                const SizedBox(height: 10),
                Text(l10n.sourceCredit(credit), style: context.text.bodySmall),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _LotsCard extends StatelessWidget {
  const _LotsCard({required this.lots, required this.total});

  static const _visible = 10;

  final List<TenderLot> lots;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = lots.take(_visible).toList();
    final hidden = total - shown.length;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, lot) in shown.indexed) ...[
            if (i > 0) Divider(color: context.palette.divider, height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(lot.name, style: context.text.titleSmall),
                        if (lot.description case final description?) ...[
                          const SizedBox(height: 2),
                          Text(description, maxLines: 3, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
                        ],
                      ],
                    ),
                  ),
                  if (lot.amount case final amount?) ...[
                    const SizedBox(width: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 110),
                      child: Text(amount, textAlign: TextAlign.end, style: context.text.bodyMedium),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (hidden > 0) ...[
            Divider(color: context.palette.divider, height: 1),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text(l10n.moreLots(hidden), style: context.text.bodySmall),
            ),
          ],
        ],
      ),
    );
  }
}

class _ContactsCard extends StatelessWidget {
  const _ContactsCard({required this.contacts, required this.onOpen});

  final List<TenderContact> contacts;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppCard(
      padding: EdgeInsets.zero,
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
                        if ([?contact.position, ?contact.phone, ?contact.email] case final lines when lines.isNotEmpty) ...[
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
                      tooltip: phone,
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
}
