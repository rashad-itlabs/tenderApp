import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/widgets/app_chip.dart';
import '../bloc/follows/follows_bloc.dart';

/// Şirkəti izləmə düyməsi. Paketi olmayanı paketlərə aparır.
class FollowButton extends StatelessWidget {
  const FollowButton({super.key, required this.companyKey, required this.name});

  final String companyKey;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (followed, locked) = context.select((FollowsBloc b) => (b.state.isFollowed(companyKey), b.state.locked));
    return AppChip(
      dense: true,
      style: AppChipStyle.soft,
      selected: followed,
      icon: locked && !followed ? Icons.lock_outline_rounded : Icons.add_rounded,
      label: followed ? l10n.followingButton : l10n.followButton,
      onTap: () => locked && !followed
          ? context.push(AppRoutes.pricing)
          : context.read<FollowsBloc>().add(FollowToggled(key: companyKey, name: name)),
    );
  }
}

/// İzləmənin nəticəsini bildirir (yalnız açıq ekranda).
class FollowFeedback extends StatelessWidget {
  const FollowFeedback({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<FollowsBloc, FollowsState>(
      listenWhen: (prev, curr) => curr.change != null && prev.change != curr.change,
      listener: (context, state) {
        if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
        final l10n = context.l10n;
        final (:followed, :failure) = state.change!.value;
        context.showSnack(
          failure?.localize(l10n) ?? (followed ? l10n.followAdded : l10n.followRemoved),
          tone: failure == null ? SnackTone.success : SnackTone.error,
        );
      },
      child: child,
    );
  }
}
