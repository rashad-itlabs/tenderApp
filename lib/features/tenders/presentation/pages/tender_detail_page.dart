import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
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
import '../../domain/entities/tender.dart';
import '../bloc/saved/saved_tenders_bloc.dart';
import '../bloc/tender_detail/tender_detail_bloc.dart';
import '../tender_labels.dart';
import '../widgets/category_tag.dart';
import '../widgets/countdown_card.dart';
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
            },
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

  Future<void> _open(BuildContext context, String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) context.showSnack(context.l10n.commonError, tone: SnackTone.error);
  }

  Future<void> _share(BuildContext context, Tender tender) async {
    await Clipboard.setData(ClipboardData(text: tender.sourceUrl ?? '${AppConstants.portalUrl}/tender/${tender.id}'));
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
                  LoadStatus.failure => ErrorView(
                      message: state.failure?.code == FailureCode.notFound
                          ? l10n.tenderNotFound
                          : state.failure!.localize(l10n),
                      onRetry: () => context.read<TenderDetailBloc>().add(const TenderDetailStarted()),
                    ),
                  LoadStatus.success => _Content(tender: tender!, onOpenDocument: (url) {
                      context.showSnack(l10n.downloadStarted);
                      _open(context, url);
                    }),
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
                          label: l10n.openOnPortal,
                          trailing: Icons.open_in_new_rounded,
                          onPressed: () => _open(context, tender.sourceUrl ?? AppConstants.portalUrl),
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
  const _Content({required this.tender, required this.onOpenDocument});

  final Tender tender;
  final ValueChanged<String> onOpenDocument;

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
            NeutralTag(label: tender.type.label(l10n)),
            StatusBadge(label: status.label(l10n), tone: status.tone, live: status == TenderStatus.active),
          ],
        ),
        const SizedBox(height: 12),
        Text(tender.title, style: context.text.headlineSmall?.copyWith(fontSize: 20, height: 1.3)),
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
        CountdownCard(tender: tender),
        const SizedBox(height: 14),
        Row(
          children: [
            _InfoTile(
              label: l10n.estimatedBudget,
              value: tender.hasBudget ? Formatters.money(tender.budget!) : l10n.budgetUnknown,
              color: tender.hasBudget ? p.success : p.textMuted,
            ),
            const SizedBox(width: 12),
            _InfoTile(label: l10n.procurementType, value: tender.type.label(l10n)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _InfoTile(label: l10n.publishedAt, value: Formatters.dateTime(tender.publishedAt)),
            const SizedBox(width: 12),
            _InfoTile(
              label: l10n.openingAt,
              value: tender.openingAt == null ? '—' : Formatters.dateTime(tender.openingAt!),
            ),
          ],
        ),
        if (tender.documents.isNotEmpty) ...[
          SectionHeader(title: l10n.documents, action: l10n.filesCount(tender.documents.length)),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < tender.documents.length; i++) ...[
                  if (i > 0) Divider(color: p.divider, height: 1),
                  _DocumentRow(document: tender.documents[i], onTap: () => onOpenDocument(tender.documents[i].url)),
                ],
              ],
            ),
          ),
        ],
      ],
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
                  Text('${document.sizeLabel} · ${document.extension}', style: context.text.bodySmall),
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
