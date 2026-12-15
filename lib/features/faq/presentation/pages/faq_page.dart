import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/header_search_field.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/faq_item.dart';
import '../bloc/faq_bloc.dart';

extension on FaqTopic {
  String label(AppLocalizations l10n) => switch (this) {
        FaqTopic.notifications => l10n.faqTopicNotifications,
        FaqTopic.payment => l10n.faqTopicPayment,
        FaqTopic.account => l10n.faqTopicAccount,
        FaqTopic.data => l10n.faqTopicData,
      };
}

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<FaqBloc>(), child: const _FaqView());
  }
}

class _FaqView extends StatefulWidget {
  const _FaqView();

  @override
  State<_FaqView> createState() => _FaqViewState();
}

class _FaqViewState extends State<_FaqView> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Məzmun tətbiqin dilində yüklənir; dil dəyişəndə yenidən.
    context.read<FaqBloc>().add(FaqStarted(Localizations.localeOf(context).languageCode));
  }

  Future<void> _launch(String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && mounted) context.showSnack(context.l10n.commonError, tone: SnackTone.error);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<FaqBloc>();
    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                HeaderAppBar(title: l10n.faqTitle),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                  child: HeaderSearchField(
                    hint: l10n.faqSearchHint,
                    onChanged: (q) => bloc.add(FaqQueryChanged(q)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<FaqBloc, FaqState>(
              builder: (context, state) {
                if (state.status.isLoading) return const LoadingView();
                if (state.status == LoadStatus.failure) {
                  return ErrorView(
                    message: state.failure!.localize(l10n),
                    onRetry: () => bloc.add(FaqStarted(Localizations.localeOf(context).languageCode)),
                  );
                }
                final visible = state.visible;
                return ListView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.only(top: 18, bottom: 40),
                  children: [
                    ChipRow(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                      children: [
                        AppChip(
                          label: l10n.commonAll,
                          selected: state.topic == null,
                          onTap: () => bloc.add(const FaqTopicChanged(null)),
                        ),
                        for (final t in FaqTopic.values)
                          AppChip(
                            label: t.label(l10n),
                            selected: state.topic == t,
                            onTap: () => bloc.add(FaqTopicChanged(t)),
                          ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 20, AppSpacing.page, 4),
                      child: Text(l10n.faqHeadline, style: context.text.titleLarge),
                    ),
                    if (visible.isEmpty)
                      EmptyView(icon: Icons.search_off_rounded, title: l10n.faqEmpty)
                    else
                      for (final item in visible)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 10, AppSpacing.page, 0),
                          child: _FaqTile(
                            item: item,
                            expanded: state.expandedId == item.id,
                            onTap: () => bloc.add(FaqItemToggled(item.id)),
                          ),
                        ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                      child: _HelpCard(
                        onWhatsapp: () => _launch(AppConstants.supportWhatsappUrl),
                        onEmail: () => _launch('mailto:${AppConstants.supportEmail}'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.item, required this.expanded, required this.onTap});

  final FaqItem item;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: expanded ? p.primarySoftBorder : (p.cardBorder ?? Colors.transparent),
          width: expanded ? 2 : 1,
        ),
        boxShadow: p.cardShadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(item.question, style: context.text.titleSmall?.copyWith(height: 1.35))),
                    const SizedBox(width: 10),
                    AnimatedRotation(
                      turns: expanded ? .125 : 0,
                      duration: const Duration(milliseconds: 220),
                      child: Icon(Icons.add_rounded, color: expanded ? p.primary : p.textMuted),
                    ),
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: expanded
                      ? Padding(
                          padding: const EdgeInsets.only(top: 10, right: 6),
                          child: MarkupText(
                            item.answer,
                            style: context.text.bodyMedium?.copyWith(height: 1.55),
                            boldColor: p.textPrimary,
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard({required this.onWhatsapp, required this.onEmail});

  final VoidCallback onWhatsapp;
  final VoidCallback onEmail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.primarySoft,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: p.primarySoftBorder),
          ),
          child: Row(
            children: [
              IconBox(icon: Icons.support_agent_rounded, size: 48, iconSize: 26, background: p.surface),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.faqHelpTitle, style: context.text.titleSmall),
                    const SizedBox(height: 2),
                    Text(l10n.faqHelpBody, style: context.text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.faqWhatsapp,
                leading: Icons.chat_rounded,
                variant: AppButtonVariant.secondary,
                onPressed: onWhatsapp,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                label: l10n.faqEmail,
                leading: Icons.mail_outline_rounded,
                variant: AppButtonVariant.secondary,
                onPressed: onEmail,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
