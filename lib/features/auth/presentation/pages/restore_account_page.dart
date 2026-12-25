import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/widgets/action_scroll_view.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/misc.dart';
import '../../domain/entities/user.dart';
import '../bloc/restore/restore_bloc.dart';

/// Silinmiş hesaba düzgün şifrə ilə giriş: 30 gün ərzində bərpa etmək olar.
class RestoreAccountPage extends StatelessWidget {
  const RestoreAccountPage({super.key, required this.pending});

  final PendingDeletion pending;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RestoreBloc>(),
      child: MultiBlocListener(
        listeners: [
          BlocListener<RestoreBloc, RestoreState>(
            listenWhen: (prev, curr) => curr.failure != null && prev.failure != curr.failure,
            listener: (context, state) {
              context.showSnack(state.failure!.value.localize(context.l10n), tone: SnackTone.error);
              if (state.signInAgain) context.pop();
            },
          ),
          BlocListener<RestoreBloc, RestoreState>(
            listenWhen: (prev, curr) => curr.restored != null && prev.restored != curr.restored,
            listener: (context, state) {
              // Ana səhifəyə router keçirir.
              if (state.restored!.value case final message?) context.showSnack(message, tone: SnackTone.success);
            },
          ),
        ],
        child: _RestoreAccountView(pending: pending),
      ),
    );
  }
}

class _RestoreAccountView extends StatelessWidget {
  const _RestoreAccountView({required this.pending});

  final PendingDeletion pending;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Uğurlu cavabdan sonra ana səhifə açılana qədər düymə yenidən basılmasın.
    final busy = context.select((RestoreBloc b) => b.state.status.isSubmitting || b.state.restored != null);
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        body: Column(
          children: [
            GradientHeader(
              padding: const EdgeInsets.only(bottom: 14),
              child: HeaderAppBar(title: l10n.authTabLogin, onBack: () => Navigator.of(context).maybePop()),
            ),
            Expanded(
              child: ActionScrollView(
                actions: [
                  AppButton(
                    label: l10n.accountRestore,
                    loading: busy,
                    onPressed: () => context.read<RestoreBloc>().add(const RestoreSubmitted()),
                  ),
                  AppButton(
                    label: l10n.menuLogout,
                    variant: AppButtonVariant.secondary,
                    onPressed: busy ? null : () => context.pop(),
                  ),
                ],
                children: [
                  const SizedBox(height: 26),
                  const Center(
                    child: IconBox(icon: Icons.hourglass_top_rounded, tone: IconTone.warning, size: 72, iconSize: 34),
                  ),
                  const SizedBox(height: 18),
                  Text(pending.title, textAlign: TextAlign.center, style: context.text.headlineSmall),
                  const SizedBox(height: 10),
                  Text(
                    pending.message,
                    textAlign: TextAlign.center,
                    style: context.text.bodyMedium?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
