import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/user.dart';
import '../bloc/verification/verification_bloc.dart';
import '../widgets/auth_header.dart';
import '../widgets/otp_input.dart';

class VerificationPage extends StatelessWidget {
  const VerificationPage({super.key, required this.ticket});

  final RegistrationTicket ticket;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<VerificationBloc>(param1: ticket)..add(const VerificationStarted()),
      child: MultiBlocListener(
        listeners: [
          BlocListener<VerificationBloc, VerificationState>(
            listenWhen: (prev, curr) => curr.failure != null && prev.failure != curr.failure,
            listener: (context, state) =>
                context.showSnack(state.failure!.value.localize(context.l10n), tone: SnackTone.error),
          ),
          BlocListener<VerificationBloc, VerificationState>(
            listenWhen: (prev, curr) => curr.message != null && prev.message != curr.message,
            listener: (context, state) {
              final l10n = context.l10n;
              final (text, tone) = switch (state.message!.value) {
                VerificationMessage.codeSent => (l10n.codeSent, SnackTone.success),
                VerificationMessage.emailSent => (l10n.emailSent, SnackTone.success),
                VerificationMessage.emailStillPending => (l10n.emailStillPending, SnackTone.info),
              };
              context.showSnack(text, tone: tone);
            },
          ),
          BlocListener<VerificationBloc, VerificationState>(
            listenWhen: (prev, curr) => curr.completed && !prev.completed,
            listener: (context, _) => context.go(AppRoutes.pricingFromRegistration),
          ),
        ],
        child: const _VerificationView(),
      ),
    );
  }
}

class _VerificationView extends StatelessWidget {
  const _VerificationView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<VerificationBloc, VerificationState>(
      builder: (context, state) {
        final bloc = context.read<VerificationBloc>();
        return Scaffold(
          extendBody: true,
          body: Column(
            children: [
              RegistrationStepsHeader(
                title: l10n.verifyTitle,
                step: 1,
                labels: [l10n.stepInfo, l10n.stepVerify, l10n.stepPayment],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, 20, AppSpacing.page, 120),
                  children: [
                    AppCard(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(l10n.verifyStatus, style: context.text.bodyMedium)),
                              Text(l10n.verifyProgress(state.done, VerificationState.total), style: context.text.titleSmall),
                            ],
                          ),
                          const SizedBox(height: 12),
                          AppProgressBar(value: state.done / VerificationState.total),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SmsCard(state: state),
                    const SizedBox(height: 14),
                    _EmailCard(state: state),
                    const SizedBox(height: 14),
                    _InfoBox(text: l10n.verifyInfo),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: state.allVerified
              ? BottomActionBar(
                  child: AppButton(
                    label: l10n.verifyContinue,
                    trailing: Icons.arrow_forward_rounded,
                    loading: state.busy == VerificationBusy.completing,
                    onPressed: () => bloc.add(const VerificationCompleted()),
                  ),
                )
              : null,
        );
      },
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.icon, required this.title, required this.subtitle, required this.verified});

  final IconData icon;
  final String title;
  final String subtitle;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        IconBox(icon: icon, size: 46, iconSize: 22, tone: verified ? IconTone.success : IconTone.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.titleSmall),
              const SizedBox(height: 2),
              Text(subtitle, style: context.text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        const SizedBox(width: 8),
        verified
            ? StatusBadge(label: l10n.statusVerified, icon: Icons.check_rounded)
            : StatusBadge(label: l10n.statusPending, tone: BadgeTone.warning, icon: Icons.schedule_rounded),
      ],
    );
  }
}

class _SmsCard extends StatelessWidget {
  const _SmsCard({required this.state});

  final VerificationState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final bloc = context.read<VerificationBloc>();
    final canResend = state.secondsLeft <= AppConstants.otpLifetime.inSeconds - 30 &&
        state.busy != VerificationBusy.resendSms;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardHeader(
            icon: Icons.sms_rounded,
            title: l10n.smsCardTitle,
            subtitle: Formatters.maskPhone(state.ticket.phone),
            verified: state.smsVerified,
          ),
          if (!state.smsVerified) ...[
            const SizedBox(height: 14),
            Text(l10n.otpHint, style: context.text.bodyMedium),
            const SizedBox(height: 12),
            OtpInput(
              length: AppConstants.otpLength,
              value: state.code,
              enabled: state.busy != VerificationBusy.sms,
              onChanged: (v) => bloc.add(VerificationCodeChanged(v)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.timer_outlined, size: 17, color: state.isCodeExpired ? p.danger : p.textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: state.isCodeExpired
                      ? Text(l10n.otpExpired, style: context.text.bodySmall?.copyWith(color: p.danger, fontWeight: FontWeight.w600))
                      : _TimerText(template: l10n.otpValidFor('\u0000'), time: Formatters.mmss(state.secondsLeft)),
                ),
                AppLink(
                  label: l10n.resend,
                  color: canResend ? null : p.textMuted,
                  onTap: canResend ? () => bloc.add(const VerificationSmsResent()) : null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppButton(
              label: l10n.confirmSms,
              loading: state.busy == VerificationBusy.sms,
              onPressed: state.code.length == AppConstants.otpLength
                  ? () => bloc.add(const VerificationSmsSubmitted())
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

/// "Kod **04:32** ərzində etibarlıdır" — vaxt qalın.
class _TimerText extends StatelessWidget {
  const _TimerText({required this.template, required this.time});

  /// Vaxtın yeri `\u0000` ilə işarələnib.
  final String template;
  final String time;

  @override
  Widget build(BuildContext context) {
    final parts = template.split('\u0000');
    final style = context.text.bodySmall;
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: parts.first),
          TextSpan(
            text: time,
            style: TextStyle(fontWeight: FontWeight.w800, color: context.palette.textPrimary, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
          if (parts.length > 1) TextSpan(text: parts.last),
        ],
      ),
    );
  }
}

class _EmailCard extends StatelessWidget {
  const _EmailCard({required this.state});

  final VerificationState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<VerificationBloc>();
    return AppCard(
      child: Column(
        children: [
          _CardHeader(
            icon: state.emailVerified ? Icons.mark_email_read_rounded : Icons.mail_rounded,
            title: l10n.emailCardTitle,
            subtitle: state.ticket.email,
            verified: state.emailVerified,
          ),
          if (!state.emailVerified) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: l10n.resendEmail,
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.medium,
                    loading: state.busy == VerificationBusy.resendEmail,
                    onPressed: () => bloc.add(const VerificationEmailResent()),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: l10n.checkStatus,
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.medium,
                    loading: state.busy == VerificationBusy.checkEmail,
                    onPressed: () => bloc.add(const VerificationEmailChecked()),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: p.surfaceMuted, borderRadius: BorderRadius.circular(18)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: p.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: context.text.bodyMedium?.copyWith(height: 1.45))),
        ],
      ),
    );
  }
}
