import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/analytics/app_events.dart';
import '../../../../core/analytics/on_shown.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/state_views.dart';

/// Məlumat aktiv paket tələb edir.
class LockedView extends StatelessWidget {
  const LockedView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return OnShown(
      onShown: () => appEvents?.stop(StopWhat.section),
      child: EmptyView(
        icon: Icons.lock_outline_rounded,
        title: l10n.lockedTitle,
        subtitle: l10n.lockedBody,
        action: AppButton(
          label: l10n.choosePlan,
          expand: false,
          size: AppButtonSize.medium,
          trailing: Icons.arrow_forward_rounded,
          onPressed: () => context.push(AppRoutes.pricing),
        ),
      ),
    );
  }
}

/// Yükləmə xətası: paket tələb olunursa [LockedView], qalan hallarda [ErrorView].
class FailureView extends StatelessWidget {
  const FailureView({super.key, required this.failure, required this.onRetry});

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => failure.code == FailureCode.subscriptionRequired
      ? const LockedView()
      : LoadErrorView(failure: failure, onRetry: onRetry);
}

/// Ekranın yüklənmə xətası: [ErrorView], tətbiqin hadisələrinə də `app_error` gedir.
class LoadErrorView extends StatelessWidget {
  const LoadErrorView({super.key, required this.failure, this.message, this.onRetry});

  final Failure failure;

  /// Verilməyibsə, xətanın öz mətni.
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => OnShown(
        onShown: () => appEvents?.error(failure),
        child: ErrorView(message: message ?? failure.localize(context.l10n), onRetry: onRetry),
      );
}
