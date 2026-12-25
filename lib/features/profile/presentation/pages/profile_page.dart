import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/glass_icon_button.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/pinned_header_bar.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../auth/presentation/bloc/auth/auth_bloc.dart';
import '../../../home/presentation/widgets/user_avatar.dart';
import '../../../intel/domain/entities/intel.dart';
import '../../../intel/presentation/bloc/availability/intel_availability_bloc.dart';
import '../../../notifications/presentation/bloc/notifications_bloc.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../settings/presentation/widgets/settings_sheets.dart';
import '../../../subscription/domain/entities/plan_terms.dart';
import '../../../subscription/domain/entities/subscription.dart';
import '../../../subscription/domain/entities/subscription_plan.dart';
import '../../../subscription/presentation/plan_labels.dart';
import '../../../subscription/presentation/widgets/locked_view.dart';
import '../../../tenders/presentation/bloc/saved/saved_tenders_bloc.dart';
import '../bloc/profile_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileBloc>()..add(const ProfileStarted()),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  Future<void> _refresh(BuildContext context) {
    final completer = Completer<void>();
    context.read<ProfileBloc>().add(ProfileStarted(completer: completer));
    context.read<IntelAvailabilityBloc>().add(const IntelAvailabilityRequested());
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = context.select((AuthBloc b) => b.state.user);
    final notifications = context.select((NotificationsBloc b) => b.state.items.length);
    final saved = context.select((SavedTendersBloc b) => b.state.ids.length);
    final sections = context.select((IntelAvailabilityBloc b) => b.state.sections);

    return Scaffold(
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listenWhen: (prev, curr) => curr.testEmail != null && prev.testEmail != curr.testEmail,
        listener: (context, state) {
          final failure = state.testEmail!.value;
          context.showSnack(
            failure?.localize(l10n) ?? l10n.testEmailSent,
            tone: failure == null ? SnackTone.success : SnackTone.error,
          );
        },
        builder: (context, state) {
          return PinnedHeaderBar(
            title: l10n.profileTitle,
            actions: const [_SettingsButton(size: 40)],
            child: RefreshIndicator(
              onRefresh: () => _refresh(context),
              child: ListView(
                padding: EdgeInsets.zero,
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  if (user != null) _Header(user: user),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.page, 18, AppSpacing.page, 120),
                    child: Column(
                      children: [
                        if (state.status.isLoading)
                          const _PackageSkeleton()
                        else if (state.status == LoadStatus.failure)
                          LoadErrorView(failure: state.failure!, onRetry: () => _refresh(context))
                        else
                          _PackageCard(subscription: state.subscription, terms: state.terms),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _StatCard(value: notifications, label: l10n.statNotifications),
                            const SizedBox(width: 10),
                            _StatCard(value: saved, label: l10n.statSaved),
                            const SizedBox(width: 10),
                            _StatCard(value: state.watchedCount, label: l10n.statCategories),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (sections.any) ...[_IntelMenu(sections: sections), const SizedBox(height: 14)],
                        _Menu(state: state),
                        if (state.canDelete) ...[
                          const SizedBox(height: 14),
                          _MenuCard(
                            items: [
                              _MenuItem(
                                icon: Icons.delete_outline_rounded,
                                label: l10n.deleteAccount,
                                danger: true,
                                onTap: () => context.push(AppRoutes.deleteAccount),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GradientHeader(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, 16, 26),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.profileTitle, style: context.text.headlineMedium?.copyWith(color: AppPalette.onHeader)),
              ),
              const _SettingsButton(size: 46),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              UserAvatar(initials: user.initials, size: 66),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -.3),
                          ),
                        ),
                        if (user.isVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified_rounded, size: 20, color: AppColors.emerald300),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      user.companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, color: AppPalette.onHeaderMuted),
                    ),
                    const SizedBox(height: 2),
                    if (user.voen.isNotEmpty)
                      Text(l10n.voenLabel(user.voen), style: const TextStyle(fontSize: 13, color: AppPalette.onHeaderFaint)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => GlassIconButton(
        icon: Icons.settings_outlined,
        size: size,
        tooltip: context.l10n.menuTheme,
        onTap: () => showThemeSheet(context),
      );
}

const _packageGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF0B1638), AppColors.blue950, AppColors.blue800],
  stops: [0, .55, 1],
);

class _PackageCard extends StatelessWidget {
  const _PackageCard({required this.subscription, this.terms = const PlanTerms()});

  final Subscription? subscription;
  final PlanTerms terms;

  String _title(AppLocalizations l10n) {
    final sub = subscription;
    if (terms.teamMember) return (sub?.plan.code ?? PlanCode.enterprise).fullName(l10n);
    if (sub == null) return l10n.noSubscription;
    return sub.isTrial ? l10n.trialTitle : sub.plan.code.fullName(l10n);
  }

  String _line(AppLocalizations l10n) {
    final sub = subscription;
    if (terms.teamMember) return l10n.teamPlan;
    if (sub == null) return l10n.noSubscriptionHint;
    final until = Formatters.date(sub.expiresAt);
    // Pulsuz günlərdə qiymət yazılmır: müştəri hələ heç nə ödəmir.
    if (sub.isTrial) return l10n.trialUntil(until);
    return '${Formatters.amount(sub.plan.price(sub.period))} ₼ ${sub.period.per(l10n)} · ${l10n.planEndsShort(until)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sub = terms.teamMember ? null : subscription;
    final trial = sub?.isTrial ?? false;
    final now = DateTime.now();
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        gradient: _packageGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: context.palette.primaryShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.workspace_premium_outlined, size: 18, color: AppColors.white),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.currentPackage,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.4, color: AppPalette.onHeaderMuted),
                ),
              ),
              if (sub != null) StatusBadge(label: l10n.packageActive, tone: BadgeTone.glass),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _title(l10n),
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.white, letterSpacing: -.5),
          ),
          const SizedBox(height: 4),
          Text(
            _line(l10n),
            style: const TextStyle(fontSize: 14, color: AppPalette.onHeaderMuted),
          ),
          if (sub != null) ...[
            const SizedBox(height: 16),
            AppProgressBar(value: sub.progress(now), onColor: true),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(l10n.daysUsed(sub.daysUsed(now)), style: const TextStyle(fontSize: 13, color: AppPalette.onHeaderMuted))),
                Text(l10n.daysLeft(sub.daysLeft(now)), style: const TextStyle(fontSize: 13, color: AppPalette.onHeaderMuted)),
              ],
            ),
          ],
          // Komanda üzvü paket almır: server bunu rədd edir.
          if (!terms.teamMember) ...[
            const SizedBox(height: 16),
            AppButton(
              label: trial ? l10n.trialButton : (sub == null ? l10n.choosePlan : l10n.upgradePlan),
              variant: AppButtonVariant.white,
              trailing: Icons.north_east_rounded,
              onPressed: () => context.push(AppRoutes.pricing),
            ),
          ],
          if (trial && terms.free.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(l10n.trialKept, style: const TextStyle(fontSize: 12.5, color: AppPalette.onHeaderMuted)),
          ],
        ],
      ),
    );
  }
}

class _PackageSkeleton extends StatelessWidget {
  const _PackageSkeleton();

  @override
  Widget build(BuildContext context) => const Skeleton(height: 230, radius: 26);
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$value', style: context.text.headlineSmall?.copyWith(fontSize: 24)),
            const SizedBox(height: 2),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.state});

  final ProfileState state;

  Future<void> _confirmLogout(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.logoutConfirmTitle),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.commonCancel)),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: dialogContext.palette.danger),
            child: Text(l10n.logoutConfirm),
          ),
        ],
      ),
    );
    if ((ok ?? false) && context.mounted) context.read<AuthBloc>().add(const AuthLogoutRequested());
  }

  void _showChannels(BuildContext context, User user) {
    final l10n = context.l10n;
    final bloc = context.read<ProfileBloc>();
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 10, AppSpacing.page, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: SheetHandle()),
              const SizedBox(height: 16),
              Text(l10n.menuChannels, style: sheetContext.text.headlineSmall),
              const SizedBox(height: 8),
              Text(
                state.subscription == null ? l10n.noSubscriptionHint : l10n.channelInfo,
                style: sheetContext.text.bodyMedium,
              ),
              const SizedBox(height: 14),
              Text(sheetContext.upper(l10n.fieldEmail), style: sheetContext.text.labelSmall),
              const SizedBox(height: 3),
              SelectableText(user.email, style: sheetContext.text.titleSmall),
              const SizedBox(height: 18),
              AppButton(
                label: l10n.testEmailButton,
                variant: AppButtonVariant.secondary,
                leading: Icons.outgoing_mail,
                onPressed: () {
                  bloc.add(const ProfileTestEmailRequested());
                  Navigator.of(sheetContext).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = context.select((AuthBloc b) => b.state.user);
    final settings = context.watch<SettingsBloc>().state;
    final languageCode = Localizations.localeOf(context).languageCode;
    final limit = state.categoryLimit;

    final items = [
      _MenuItem(
        icon: Icons.category_outlined,
        label: l10n.menuCategories,
        value: '${state.watchedCount} / ${limit ?? '∞'}',
        onTap: () => context.push(AppRoutes.categories),
      ),
      _MenuItem(
        icon: Icons.notifications_active_outlined,
        label: l10n.menuChannels,
        value: l10n.channelEmailOnly,
        onTap: user == null ? null : () => _showChannels(context, user),
      ),
      _MenuItem(
        icon: Icons.phone_iphone_rounded,
        label: l10n.pushSettingsTitle,
        onTap: () => context.push(AppRoutes.pushSettings),
      ),
      _MenuItem(
        icon: Icons.receipt_long_outlined,
        label: l10n.menuPayments,
        onTap: () => context.push(AppRoutes.payments),
      ),
      _MenuItem(
        icon: Icons.apartment_rounded,
        label: l10n.menuCompany,
        onTap: user == null ? null : () => context.push(AppRoutes.profileEdit, extra: user),
      ),
      _MenuItem(
        icon: Icons.translate_rounded,
        label: l10n.menuLanguage,
        value: SupportedLanguages.nativeNames[languageCode],
        onTap: () => showLanguageSheet(context),
      ),
      _MenuItem(
        icon: settings.theme.icon,
        label: l10n.menuTheme,
        value: settings.theme.label(l10n),
        onTap: () => showThemeSheet(context),
      ),
      _MenuItem(
        icon: Icons.help_outline_rounded,
        label: l10n.menuFaq,
        onTap: () => context.push(AppRoutes.faq),
      ),
      _MenuItem(
        icon: Icons.logout_rounded,
        label: l10n.menuLogout,
        danger: true,
        onTap: () => _confirmLogout(context),
      ),
    ];

    return _MenuCard(items: items);
  }
}

/// Dövlət satınalmalarının planları, müqavilələri və nəticələri üzrə bölmələr.
class _IntelMenu extends StatelessWidget {
  const _IntelMenu({required this.sections});

  final MarketSections sections;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.intelTitle, padding: const EdgeInsets.only(top: 8, bottom: 10)),
        _MenuCard(
          items: [
            for (final (icon, label, route) in [
              if (sections.plans) (Icons.event_note_outlined, l10n.plansTitle, AppRoutes.plans),
              if (sections.contracts) (Icons.handshake_outlined, l10n.contractsTitle, AppRoutes.contracts),
              if (sections.contacts) (Icons.contact_phone_outlined, l10n.contactsSection, AppRoutes.contacts),
              if (sections.intel) ...[
                (Icons.history_rounded, l10n.pastTendersTitle, AppRoutes.pastTenders),
                (Icons.emoji_events_outlined, l10n.competitorsTitle, AppRoutes.competitors),
                (Icons.account_balance_outlined, l10n.buyersTitle, AppRoutes.buyers),
                (Icons.query_stats_rounded, l10n.analyticsTitle, AppRoutes.analytics),
              ],
            ])
              _MenuItem(
                icon: icon,
                label: label,
                // Analitika alt menyunun bölməsidir, ona görə üstə açılmır, ora keçilir.
                onTap: () => route == AppRoutes.analytics ? context.go(route) : context.push(route),
              ),
          ],
        ),
      ],
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.items});

  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) => AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (i, item) in items.indexed) ...[
              if (i > 0) Divider(color: context.palette.divider, height: 1),
              item,
            ],
          ],
        ),
      );
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.label, this.value, this.onTap, this.danger = false});

  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Row(
          children: [
            IconBox(icon: icon, tone: danger ? IconTone.danger : IconTone.primary, size: 44, iconSize: 21),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: context.text.titleSmall?.copyWith(color: danger ? p.danger : null),
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: 8),
              // Flex deyil: başlıq bütün boş yeri alsın, dəyər isə ən çox 140pt olsun.
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Text(
                  value!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(color: p.textMuted, fontWeight: FontWeight.w600),
                ),
              ),
            ],
            if (!danger) ...[
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, color: p.textMuted),
            ],
          ],
        ),
      ),
    );
  }
}
