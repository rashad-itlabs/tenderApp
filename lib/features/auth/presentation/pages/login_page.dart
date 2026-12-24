import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/field_error.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../domain/entities/user.dart';
import '../bloc/login/login_bloc.dart';
import '../widgets/approval_pending_dialog.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginBloc>(),
      child: MultiBlocListener(
        listeners: [
          BlocListener<LoginBloc, LoginState>(
            listenWhen: (prev, curr) => curr.failure != null && prev.failure != curr.failure,
            listener: (context, state) =>
                context.showSnack(state.failure!.value.localize(context.l10n), tone: SnackTone.error),
          ),
          BlocListener<LoginBloc, LoginState>(
            listenWhen: (prev, curr) => curr.outcome != null && prev.outcome != curr.outcome,
            listener: (context, state) => switch (state.outcome!.value) {
              // Ana səhifəyə router keçirir.
              LoggedIn() => null,
              NeedsVerification(:final ticket) => context.push(AppRoutes.verification, extra: ticket),
              AwaitingApproval() => showApprovalPendingDialog(context),
              final PendingDeletion pending => context.push(AppRoutes.restoreAccount, extra: pending),
            },
          ),
        ],
        child: const _LoginView(),
      ),
    );
  }
}

class _LoginView extends StatelessWidget {
  const _LoginView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    return Scaffold(
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          children: [
            GradientHeader(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 84),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const AppLogo(size: 52, inverted: true),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Wordmark(fontSize: 25, onHeader: true),
                          const SizedBox(height: 3),
                          Text(
                            l10n.appTagline,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: AppPalette.onHeaderMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Text(
                    l10n.loginTitle,
                    textAlign: TextAlign.center,
                    style: context.text.headlineMedium?.copyWith(color: AppPalette.onHeader, fontSize: 26),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.loginSubtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14.5, height: 1.45, color: AppPalette.onHeaderMuted),
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -60),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppSpacing.page),
                    child: _LoginCard(),
                  ),
                  const SizedBox(height: 20),
                  Text.rich(
                    TextSpan(
                      text: '${l10n.noAccount} ',
                      style: TextStyle(color: p.textSecondary, fontWeight: FontWeight.w500),
                      children: [
                        WidgetSpan(
                          alignment: PlaceholderAlignment.baseline,
                          baseline: TextBaseline.alphabetic,
                          child: AppLink(label: l10n.registerLink, fontSize: 14, onTap: () => context.push(AppRoutes.register)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.verified_user_outlined, size: 16, color: p.success),
                      const SizedBox(width: 6),
                      Text(l10n.secureNote, style: context.text.bodySmall),
                    ],
                  ),
                  SizedBox(height: MediaQuery.paddingOf(context).bottom),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final bloc = context.read<LoginBloc>();
    return BlocBuilder<LoginBloc, LoginState>(
      builder: (context, state) {
        void submit() {
          FocusScope.of(context).unfocus();
          bloc.add(const LoginSubmitted());
        }

        return AppCard(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
          radius: 28,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedTabs(
                  items: [SegmentItem(l10n.authTabLogin), SegmentItem(l10n.authTabRegister)],
                  selectedIndex: 0,
                  onChanged: (i) {
                    if (i == 1) context.push(AppRoutes.register);
                  },
                ),
                const SizedBox(height: 18),
                AppTextField(
                  label: l10n.fieldEmail,
                  hint: l10n.emailHint,
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email, AutofillHints.username],
                  errorText: state.emailError.text(l10n, visible: state.showErrors),
                  onChanged: (v) => bloc.add(LoginEmailChanged(v)),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: l10n.fieldPassword,
                  hint: l10n.loginPasswordHint,
                  prefixIcon: Icons.lock_outline_rounded,
                  obscure: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  errorText: state.passwordError.text(l10n, visible: state.showErrors),
                  onChanged: (v) => bloc.add(LoginPasswordChanged(v)),
                  onSubmitted: (_) => submit(),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => bloc.add(const LoginRememberToggled()),
                      child: Row(
                        children: [
                          AppCheckbox(value: state.remember, size: 22),
                          const SizedBox(width: 8),
                          Text(l10n.rememberMe, style: TextStyle(fontWeight: FontWeight.w600, color: p.textSecondary)),
                        ],
                      ),
                    ),
                    const Spacer(),
                    AppLink(label: l10n.forgotPassword, onTap: () => context.showSnack(l10n.commonComingSoon)),
                  ],
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: l10n.loginButton,
                  trailing: Icons.arrow_forward_rounded,
                  loading: state.status.isSubmitting,
                  onPressed: submit,
                ),
                const SizedBox(height: 16),
                OrDivider(label: l10n.orDivider),
                const SizedBox(height: 16),
                AppButton(
                  label: l10n.loginWithSms,
                  variant: AppButtonVariant.secondary,
                  leading: Icons.sms_outlined,
                  onPressed: () => context.showSnack(l10n.commonComingSoon),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
