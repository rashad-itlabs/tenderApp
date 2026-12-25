import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../subscription/presentation/widgets/locked_view.dart';
import '../bloc/push_kinds/push_kinds_bloc.dart';

/// Push bildirişlərinin növləri: hər biri açılıb-bağlanır (serverdə saxlanılır).
class PushSettingsPage extends StatelessWidget {
  const PushSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PushKindsBloc>()..add(const PushKindsStarted()),
      child: const _PushSettingsView(),
    );
  }
}

class _PushSettingsView extends StatelessWidget {
  const _PushSettingsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            padding: const EdgeInsets.only(bottom: 14),
            child: HeaderAppBar(title: l10n.pushSettingsTitle),
          ),
          Expanded(
            child: BlocConsumer<PushKindsBloc, PushKindsState>(
              listenWhen: (prev, curr) => curr.saveFailure != null && prev.saveFailure != curr.saveFailure,
              listener: (context, state) =>
                  context.showSnack(state.saveFailure!.value.localize(context.l10n), tone: SnackTone.error),
              builder: (context, state) {
                if (state.kinds.isEmpty && state.status.isLoading) return const LoadingView();
                const padding = EdgeInsets.fromLTRB(AppSpacing.page, 18, AppSpacing.page, 40);
                if (state.unavailable) {
                  return ListView(
                    padding: padding,
                    children: [
                      EmptyView(icon: Icons.notifications_paused_outlined, title: l10n.pushSettingsUnavailable),
                    ],
                  );
                }
                if (state.kinds.isEmpty && state.failure != null) {
                  return ListView(
                    padding: padding,
                    children: [
                      LoadErrorView(
                        failure: state.failure!,
                        onRetry: () => context.read<PushKindsBloc>().add(const PushKindsStarted()),
                      ),
                    ],
                  );
                }
                return ListView(
                  padding: padding,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
                      child: Text(l10n.pushSettingsHint, style: context.text.bodyMedium),
                    ),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (final (i, kind) in state.kinds.indexed) ...[
                            if (i > 0) Divider(color: context.palette.divider, height: 1),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
                              child: Row(
                                children: [
                                  Expanded(child: Text(kind.title, style: context.text.titleSmall)),
                                  const SizedBox(width: 8),
                                  Switch(
                                    value: kind.on,
                                    onChanged: (on) => context.read<PushKindsBloc>().add(PushKindToggled(kind.kind, on: on)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
                      child: Text(l10n.pushPermissionHint, style: context.text.bodySmall),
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
