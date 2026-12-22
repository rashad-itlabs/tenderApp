import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../auth/presentation/widgets/otp_input.dart';
import '../../domain/entities/contact_code.dart';
import '../bloc/contact_code/contact_code_bloc.dart';

/// Yeni nömrəyə SMS ilə, yeni ünvana məktubla gedən kod üçün pəncərə. `true` — kod düzgündür, nömrə və ya ünvan dəyişib.
Future<bool> showContactCodeDialog(BuildContext context, ContactCode sent) async {
  final confirmed = await showDialog<bool>(
    context: context,
    // Təsadüfi toxunuş gələn kodu itirməsin: bağlamaq üçün "Ləğv et" var.
    barrierDismissible: false,
    builder: (_) => BlocProvider(
      create: (_) => sl<ContactCodeBloc>(param1: sent)..add(const ContactCodeStarted()),
      child: const _ContactCodeDialog(),
    ),
  );
  return confirmed ?? false;
}

class _ContactCodeDialog extends StatelessWidget {
  const _ContactCodeDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final bloc = context.read<ContactCodeBloc>();
    return BlocConsumer<ContactCodeBloc, ContactCodeState>(
      listenWhen: (prev, curr) => !prev.confirmed && curr.confirmed,
      listener: (context, _) => Navigator.of(context).pop(true),
      builder: (context, state) {
        final failure = state.failure;
        final confirming = state.busy == ContactCodeBusy.confirm || state.confirmed;
        final byLetter = state.channel == ContactChannel.email;
        final muted = context.text.bodySmall;
        final danger = muted?.copyWith(color: p.danger, fontWeight: FontWeight.w600);
        return PopScope(
          // Yoxlama gedərkən bağlansa, nömrənin və ya ünvanın dəyişib-dəyişmədiyi bilinməzdi.
          canPop: state.busy != ContactCodeBusy.confirm,
          child: Dialog(
            insetPadding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(byLetter ? l10n.emailCodeTitle : l10n.phoneCodeTitle, style: context.text.titleLarge),
                  const SizedBox(height: 8),
                  Text(byLetter ? l10n.emailCodeSent : l10n.phoneCodeSent, style: context.text.bodyMedium),
                  const SizedBox(height: 2),
                  Text(state.to, style: context.text.titleMedium),
                  const SizedBox(height: 16),
                  OtpInput(
                    length: AppConstants.otpLength,
                    value: state.code,
                    autofocus: true,
                    hasError: failure != null,
                    onChanged: (v) => bloc.add(ContactCodeChanged(v)),
                  ),
                  const SizedBox(height: 10),
                  if (failure != null)
                    Semantics(liveRegion: true, child: Text(failure.localize(l10n), style: danger))
                  else if (state.isExpired)
                    Text(l10n.otpExpired, style: danger)
                  else
                    Text(l10n.otpValidFor(Formatters.mmss(state.secondsLeft)), style: muted),
                  if (byLetter) ...[
                    const SizedBox(height: 4),
                    Text(l10n.emailCodeSpam, style: muted),
                  ],
                  const SizedBox(height: 16),
                  AppButton(
                    label: l10n.codeConfirm,
                    loading: confirming,
                    onPressed: state.canSubmit ? () => bloc.add(const ContactCodeSubmitted()) : null,
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: state.canResend ? () => bloc.add(const ContactCodeResent()) : null,
                    child: Text(
                      state.resendSecondsLeft > 0
                          ? l10n.resendIn(Formatters.mmss(state.resendSecondsLeft))
                          : l10n.resend,
                    ),
                  ),
                  TextButton(
                    onPressed: confirming ? null : () => Navigator.of(context).pop(false),
                    child: Text(l10n.commonCancel),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
