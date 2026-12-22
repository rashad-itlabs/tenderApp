import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/field_error.dart';
import '../../../../core/utils/input_formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../auth/presentation/widgets/az_country_code.dart';
import '../bloc/edit/profile_edit_bloc.dart';
import '../widgets/contact_code_dialog.dart';

/// Şirkət məlumatları.
class ProfileEditPage extends StatelessWidget {
  const ProfileEditPage({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileEditBloc>(param1: user),
      child: MultiBlocListener(
        listeners: [
          BlocListener<ProfileEditBloc, ProfileEditState>(
            listenWhen: (prev, curr) => curr.failure != null && prev.failure != curr.failure,
            listener: (context, state) =>
                context.showSnack(state.failure!.value.localize(context.l10n), tone: SnackTone.error),
          ),
          BlocListener<ProfileEditBloc, ProfileEditState>(
            listenWhen: (prev, curr) => curr.codeSent != null && prev.codeSent != curr.codeSent,
            listener: (context, state) async {
              final bloc = context.read<ProfileEditBloc>();
              final sent = state.codeSent!.value;
              // Pəncərə kodsuz bağlansa, sonrakı heç nə yazılmır: forma olduğu kimi qalır.
              if (await showContactCodeDialog(context, sent)) bloc.add(ProfileEditCodeConfirmed(sent));
            },
          ),
          BlocListener<ProfileEditBloc, ProfileEditState>(
            listenWhen: (prev, curr) => prev.status != curr.status && curr.status == FormStatus.success,
            listener: (context, _) {
              context.showSnack(context.l10n.profileSaved, tone: SnackTone.success);
              context.pop();
            },
          ),
        ],
        child: _ProfileEditView(user: user),
      ),
    );
  }
}

class _ProfileEditView extends StatelessWidget {
  const _ProfileEditView({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ProfileEditBloc>();
    return BlocBuilder<ProfileEditBloc, ProfileEditState>(
      builder: (context, state) {
        String? error(FieldError? e) => e.text(l10n, visible: state.showErrors);
        return Scaffold(
          extendBody: true,
          body: Column(
            children: [
              GradientHeader(
                padding: const EdgeInsets.only(bottom: 14),
                child: HeaderAppBar(title: l10n.menuCompany),
              ),
              Expanded(
                child: ListView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, 18, AppSpacing.page, 120),
                  children: [
                    AppCard(
                      child: Column(
                        children: [
                          AppTextField(
                            label: l10n.fieldFullName,
                            prefixIcon: Icons.person_outline_rounded,
                            initialValue: state.fullName,
                            textInputAction: TextInputAction.next,
                            errorText: error(state.fullNameError),
                            onChanged: (v) => bloc.add(ProfileEditFullNameChanged(v)),
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: l10n.fieldCompany,
                            prefixIcon: Icons.apartment_rounded,
                            initialValue: state.companyName,
                            textInputAction: TextInputAction.next,
                            errorText: error(state.companyError),
                            onChanged: (v) => bloc.add(ProfileEditCompanyChanged(v)),
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: l10n.fieldPhone,
                            hint: l10n.phoneHint,
                            keyboardType: TextInputType.phone,
                            inputFormatters: const [AzPhoneInputFormatter()],
                            prefix: const AzCountryCode(),
                            initialValue: AzPhoneInputFormatter.format(state.phone),
                            errorText: error(state.phoneError),
                            onChanged: (v) => bloc.add(ProfileEditPhoneChanged(v)),
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: l10n.fieldEmail,
                            hint: l10n.emailHint,
                            prefixIcon: Icons.mail_outline_rounded,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            initialValue: state.email,
                            errorText: error(state.emailError),
                            onChanged: (v) => bloc.add(ProfileEditEmailChanged(v)),
                          ),
                          if (user.voen.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            AppTextField(
                              label: l10n.fieldVoen,
                              prefixIcon: Icons.badge_outlined,
                              initialValue: user.voen,
                              readOnly: true,
                              dashed: true,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: BottomActionBar(
            child: AppButton(
              label: l10n.commonSave,
              leading: Icons.check_rounded,
              loading: state.status.isSubmitting,
              onPressed: () {
                FocusScope.of(context).unfocus();
                bloc.add(const ProfileEditSubmitted());
              },
            ),
          ),
        );
      },
    );
  }
}
