import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/analytics/app_events.dart';
import '../../../../core/analytics/on_shown.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/field_error.dart';
import '../../../../core/utils/input_formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../subscription/presentation/widgets/note_box.dart';
import '../bloc/register/register_bloc.dart';
import '../widgets/auth_header.dart';
import '../widgets/az_country_code.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  /// Qeydiyyatın addımları (tətbiqin hadisələri); hər biri bir dəfə gedir.
  static void _steps(RegisterState state) {
    final events = appEvents;
    if (events == null) return;
    if (state.emailError == null && state.phoneError == null) events.registerStep(RegisterStep.contacts);
    if (state.voenStatus == VoenStatus.verified) events.registerStep(RegisterStep.voen);
    if (state.ticket != null) events.registerStep(RegisterStep.account);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RegisterBloc>(),
      child: MultiBlocListener(
        listeners: [
          BlocListener<RegisterBloc, RegisterState>(
            listenWhen: (prev, curr) => curr.failure != null && prev.failure != curr.failure,
            listener: (context, state) =>
                context.showSnack(state.failure!.value.localize(context.l10n), tone: SnackTone.error),
          ),
          BlocListener<RegisterBloc, RegisterState>(
            listenWhen: (prev, curr) => curr.ticket != null && prev.ticket != curr.ticket,
            listener: (context, state) => context.push(AppRoutes.verification, extra: state.ticket),
          ),
          BlocListener<RegisterBloc, RegisterState>(listener: (_, state) => _steps(state)),
        ],
        child: OnShown(
          onShown: () => appEvents?.registerStep(RegisterStep.open),
          child: const _RegisterView(),
        ),
      ),
    );
  }
}

class _RegisterView extends StatelessWidget {
  const _RegisterView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<RegisterBloc>();
    return BlocBuilder<RegisterBloc, RegisterState>(
      builder: (context, state) {
        String? error(FieldError? e) => e.text(l10n, visible: state.showErrors);
        final voenVerified = state.voenStatus == VoenStatus.verified;

        return Scaffold(
          extendBody: true,
          body: Column(
            children: [
              RegistrationStepsHeader(
                title: l10n.registerTitle,
                step: 0,
                labels: [l10n.stepInfo, l10n.stepVerify, l10n.stepReview],
              ),
              Expanded(
                child: AutofillGroup(
                  child: ListView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(AppSpacing.page, 20, AppSpacing.page, 120),
                    children: [
                      NoteBox(text: l10n.registerFree, icon: Icons.card_giftcard_rounded, positive: true),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: '${l10n.fieldFullName} *',
                        hint: l10n.fullNameHint,
                        prefixIcon: Icons.person_outline_rounded,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        errorText: error(state.fullNameError),
                        onChanged: (v) => bloc.add(RegisterFullNameChanged(v)),
                      ),
                      const SizedBox(height: 16),
                      Text(context.upper('${l10n.fieldVoen} *'), style: context.text.labelSmall),
                      const SizedBox(height: 7),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: AppTextField(
                              hint: l10n.voenHint,
                              prefixIcon: Icons.badge_outlined,
                              keyboardType: TextInputType.number,
                              monospace: true,
                              success: voenVerified,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              suffix: switch (state.voenStatus) {
                                VoenStatus.verified => Icon(Icons.check_circle_rounded, color: context.palette.success, size: 22),
                                VoenStatus.checking => const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                                _ => null,
                              },
                              errorText: error(state.voenError),
                              onChanged: (v) => bloc.add(RegisterVoenChanged(v)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            height: 50,
                            child: AppButton(
                              label: l10n.voenCheck,
                              variant: AppButtonVariant.secondary,
                              size: AppButtonSize.medium,
                              expand: false,
                              onPressed: state.voenStatus == VoenStatus.checking
                                  ? null
                                  : () => bloc.add(const RegisterVoenCheckRequested()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: l10n.fieldCompany,
                        labelHint: l10n.fieldCompanyHint,
                        hint: l10n.companyPlaceholder,
                        prefixIcon: Icons.apartment_rounded,
                        initialValue: state.companyName,
                        readOnly: true,
                        dashed: true,
                        suffix: voenVerified
                            ? StatusBadge(label: l10n.autoBadge, icon: Icons.auto_awesome_rounded)
                            : null,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: '${l10n.fieldEmail} *',
                        hint: l10n.emailHint,
                        prefixIcon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        errorText: error(state.emailError),
                        onChanged: (v) => bloc.add(RegisterEmailChanged(v)),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: '${l10n.fieldPhone} *',
                        hint: l10n.phoneHint,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.telephoneNumberNational],
                        inputFormatters: const [AzPhoneInputFormatter()],
                        prefix: const AzCountryCode(),
                        errorText: error(state.phoneError),
                        onChanged: (v) => bloc.add(RegisterPhoneChanged(v)),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: '${l10n.fieldPassword} *',
                        hint: l10n.passwordHint,
                        prefixIcon: Icons.lock_outline_rounded,
                        obscure: true,
                        autofillHints: const [AutofillHints.newPassword],
                        errorText: error(state.passwordError),
                        onChanged: (v) => bloc.add(RegisterPasswordChanged(v)),
                      ),
                      if (state.password.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _PasswordStrength(strength: state.passwordStrength),
                      ],
                      const SizedBox(height: 18),
                      const _SecurityNote(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: BottomActionBar(
            child: AppButton(
              label: l10n.registerButton,
              trailing: Icons.arrow_forward_rounded,
              loading: state.status.isSubmitting,
              onPressed: () {
                FocusScope.of(context).unfocus();
                bloc.add(const RegisterSubmitted());
              },
            ),
          ),
        );
      },
    );
  }
}

class _PasswordStrength extends StatelessWidget {
  const _PasswordStrength({required this.strength});

  /// 1..4
  final int strength;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final (color, label) = switch (strength) {
      <= 1 => (p.danger, l10n.pwWeak),
      2 => (p.warning, l10n.pwMedium),
      _ => (p.success, l10n.pwStrong),
    };
    return Row(
      children: [
        for (var i = 0; i < 4; i++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 5,
              decoration: BoxDecoration(
                color: i < strength ? color : p.surfaceMuted,
                borderRadius: AppRadius.pillAll,
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}

class _SecurityNote extends StatelessWidget {
  const _SecurityNote();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.primarySoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.primarySoftBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_rounded, color: p.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.upper(l10n.registerNoteTitle),
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, letterSpacing: .4, color: p.primaryStrong),
                ),
                const SizedBox(height: 4),
                Text(l10n.registerNoteBody, style: context.text.bodyMedium?.copyWith(height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
