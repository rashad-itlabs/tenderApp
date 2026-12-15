import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../bloc/saved/saved_tenders_bloc.dart';
import '../widgets/tender_card.dart';

class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  Future<void> _refresh(BuildContext context) {
    final completer = Completer<void>();
    context.read<SavedTendersBloc>().add(SavedTendersStarted(completer: completer));
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: BlocBuilder<SavedTendersBloc, SavedTendersState>(
        builder: (context, state) {
          return Column(
            children: [
              GradientHeader(
                padding: const EdgeInsets.only(top: 8, bottom: 18),
                child: HeaderAppBar(
                  title: l10n.savedTitle,
                  showBack: false,
                  subtitle: Text(
                    l10n.tenderCount(state.tenders.length),
                    style: const TextStyle(fontSize: 13, color: AppPalette.onHeaderMuted),
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _refresh(context),
                  child: _body(context, state),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, SavedTendersState state) {
    final l10n = context.l10n;
    const padding = EdgeInsets.fromLTRB(AppSpacing.page, 18, AppSpacing.page, 120);
    if (state.tenders.isEmpty && state.status.isLoading) {
      return ListView.separated(
        padding: padding,
        itemCount: 2,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (_, _) => const TenderCardSkeleton(),
      );
    }
    if (state.tenders.isEmpty && state.status == LoadStatus.failure) {
      return ListView(
        padding: padding,
        children: [
          ErrorView(
            message: state.failure!.localize(l10n),
            onRetry: () => context.read<SavedTendersBloc>().add(const SavedTendersStarted()),
          ),
        ],
      );
    }
    if (state.tenders.isEmpty) {
      return ListView(
        padding: padding,
        children: [
          EmptyView(
            icon: Icons.bookmark_border_rounded,
            title: l10n.savedEmpty,
            subtitle: l10n.savedEmptyHint,
            action: AppButton(
              label: l10n.navTenders,
              expand: false,
              size: AppButtonSize.medium,
              trailing: Icons.arrow_forward_rounded,
              onPressed: () => context.go(AppRoutes.tenders),
            ),
          ),
        ],
      );
    }
    return ListView.separated(
      padding: padding,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: state.tenders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (_, i) => TenderCard(tender: state.tenders[i]),
    );
  }
}
