import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/extensions/link_x.dart';
import '../../../../core/utils/field_error.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/action_scroll_view.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/bloc/auth/auth_bloc.dart';
import '../../domain/entities/account_deletion.dart';
import '../bloc/deletion/account_deletion_bloc.dart';
import '../widgets/deletion_box.dart';

/// "Hesabı sil": nə silinəcək və nə qalacaq, sonra şifrə. Hesab bağlananda
/// "Hesabınız bağlandı" ekranını router açır.
class DeleteAccountPage extends StatelessWidget {
  const DeleteAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AccountDeletionBloc>()..add(const AccountDeletionStarted()),
      child: MultiBlocListener(
        listeners: [
          BlocListener<AccountDeletionBloc, AccountDeletionState>(
            listenWhen: (prev, curr) => prev.closed == null && curr.closed != null,
            listener: (context, state) => context.read<AuthBloc>().add(AuthAccountDeleted(state.closed!)),
          ),
          BlocListener<AccountDeletionBloc, AccountDeletionState>(
            listenWhen: (prev, curr) => curr.failure != null && prev.failure != curr.failure,
            listener: (context, state) =>
                context.showSnack(state.failure!.value.localize(context.l10n), tone: SnackTone.error),
          ),
        ],
        child: const _DeleteAccountView(),
      ),
    );
  }
}

class _DeleteAccountView extends StatelessWidget {
  const _DeleteAccountView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<AccountDeletionBloc>();
    return BlocBuilder<AccountDeletionBloc, AccountDeletionState>(
      builder: (context, state) {
        final onPassword = state.step == AccountDeletionStep.password;
        return PopScope(
          // Sorğu gedərkən bağlansa, hesabın silinib-silinmədiyi bilinməzdi.
          canPop: !onPassword && !state.submitting,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) bloc.add(const AccountDeletionBack());
          },
          child: Scaffold(
            body: Column(
              children: [
                GradientHeader(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: HeaderAppBar(title: l10n.deleteAccount, onBack: () => Navigator.of(context).maybePop()),
                ),
                Expanded(
                  child: switch (state.info) {
                    null when state.loadFailure != null && !state.status.isLoading => ErrorView(
                        message: state.loadFailure!.localize(l10n),
                        onRetry: () => bloc.add(const AccountDeletionStarted()),
                      ),
                    null => const LoadingView(),
                    final info when info.refusal != null => _Refusal(info: info),
                    _ when onPassword => _Password(state: state),
                    final info => _Warning(info: info),
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning({required this.info});

  final AccountDeletion info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final boxes = [
      if (info.teamNote case final note?) DeletionBox(tone: DeletionBoxTone.warning, lines: [note]),
      if (info.erase.isNotEmpty)
        DeletionBox(tone: DeletionBoxTone.erase, title: l10n.deleteAccountErased, lines: info.erase),
      if (info.keep.isNotEmpty)
        DeletionBox(tone: DeletionBoxTone.keep, title: l10n.deleteAccountKept, lines: info.keep),
      if (info.planNote case final note?) DeletionBox(tone: DeletionBoxTone.warning, lines: [note]),
    ];
    return ActionScrollView(
      actions: [
        AppButton(
          label: l10n.verifyContinue,
          variant: AppButtonVariant.danger,
          onPressed: () => context.read<AccountDeletionBloc>().add(const AccountDeletionContinued()),
        ),
        AppButton(label: l10n.commonCancel, variant: AppButtonVariant.secondary, onPressed: () => context.pop()),
      ],
      children: [
        Text(l10n.deleteAccountTitle, style: context.text.headlineSmall),
        const SizedBox(height: 14),
        for (final box in boxes) ...[box, const SizedBox(height: 10)],
        if (info.note case final note?) ...[
          const SizedBox(height: 4),
          Text(note, style: context.text.bodyMedium?.copyWith(height: 1.5)),
        ],
      ],
    );
  }
}

class _Password extends StatefulWidget {
  const _Password({required this.state});

  final AccountDeletionState state;

  @override
  State<_Password> createState() => _PasswordState();
}

class _PasswordState extends State<_Password> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = widget.state;
    final bloc = context.read<AccountDeletionBloc>();

    void submit() {
      _focus.unfocus();
      bloc.add(const AccountDeletionSubmitted());
    }

    return ActionScrollView(
      actions: [
        AppButton(
          label: state.isLocked ? '${l10n.deleteAccount} (${Formatters.mmss(state.lockedSeconds)})' : l10n.deleteAccount,
          variant: AppButtonVariant.danger,
          loading: state.submitting,
          onPressed: state.canSubmit ? submit : null,
        ),
        AppButton(
          label: l10n.commonCancel,
          variant: AppButtonVariant.secondary,
          onPressed: state.submitting ? null : () => context.pop(),
        ),
      ],
      children: [
        Text(l10n.deletePasswordTitle, style: context.text.headlineSmall),
        const SizedBox(height: 6),
        Text(l10n.deletePasswordHint, style: context.text.bodyMedium),
        const SizedBox(height: 18),
        AppTextField(
          label: l10n.fieldPassword,
          hint: l10n.loginPasswordHint,
          prefixIcon: Icons.lock_outline_rounded,
          focusNode: _focus,
          obscure: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          errorText: state.refusal.isNotEmpty
              ? state.refusal
              : state.passwordError.text(l10n, visible: state.showErrors && !state.submitting),
          onChanged: (v) => bloc.add(AccountDeletionPasswordChanged(v)),
          onSubmitted: (_) => submit(),
        ),
        const SizedBox(height: 8),
        Text(l10n.deletePasswordTries, style: context.text.bodySmall),
      ],
    );
  }
}

/// Hesabı hələ silmək olmaz: səbəbi server yazır.
class _Refusal extends StatelessWidget {
  const _Refusal({required this.info});

  final AccountDeletion info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final team = info.refusal == DeletionRefusal.team;
    return ActionScrollView(
      actions: [
        if (team) ...[
          // Komandanın lövhəsi saytdadır.
          AppButton(label: l10n.goToTeam, onPressed: () => context.openLink('${ApiConfig.baseUrl}/panel')),
          AppButton(
            label: l10n.writeToUs,
            variant: AppButtonVariant.secondary,
            onPressed: () => context.openLink('mailto:${AppConstants.supportEmail}'),
          ),
        ] else
          AppButton(label: l10n.commonOk, onPressed: () => context.pop()),
      ],
      children: [
        const SizedBox(height: 26),
        Center(
          child: IconBox(
            icon: team ? Icons.groups_outlined : Icons.lock_outline_rounded,
            tone: IconTone.warning,
            size: 72,
            iconSize: 34,
          ),
        ),
        const SizedBox(height: 18),
        Text(info.title ?? l10n.deleteAccount, textAlign: TextAlign.center, style: context.text.headlineSmall),
        if (info.teamNote case final note?) ...[
          const SizedBox(height: 10),
          Text(note, textAlign: TextAlign.center, style: context.text.bodyMedium?.copyWith(height: 1.5)),
        ],
        if (info.message case final message?) ...[
          const SizedBox(height: 18),
          DeletionBox(tone: DeletionBoxTone.warning, lines: [message]),
        ],
      ],
    );
  }
}
