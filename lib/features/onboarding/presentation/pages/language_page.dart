import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../domain/repositories/onboarding_repository.dart';

/// İlk ekran: əvvəlcə dil, qalanı ondan sonra. Dil seçilməyincə hər açılışda göstərilir.
/// Telefonun dili heç bir variantı qabağa çıxarmır.
class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  /// Dil hələ bilinmir, ona görə başlıq hər üçündədir.
  static const _titles = {'az': 'Dili seçin', 'ru': 'Выберите язык', 'en': 'Choose a language'};

  void _choose(BuildContext context, String code) {
    context.read<SettingsBloc>().add(SettingsLanguageChanged(code));
    if (sl<OnboardingRepository>().isCompleted) {
      context.go(AppRoutes.login);
    } else {
      // `push`: səhv basılıbsa, "Geri" bura qaytarır.
      context.push(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Kiçik telefonda üç düymə də sürüşdürmədən görünsün.
    final compact = MediaQuery.sizeOf(context).height < 700;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            GradientHeader(
              padding: compact ? const EdgeInsets.fromLTRB(24, 14, 24, 72) : const EdgeInsets.fromLTRB(24, 48, 24, 96),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    AppLogo(size: compact ? 52 : 76, inverted: true),
                    SizedBox(height: compact ? 10 : 18),
                    FittedBox(fit: BoxFit.scaleDown, child: Wordmark(fontSize: compact ? 25 : 32, onHeader: true)),
                    SizedBox(height: compact ? 12 : 34),
                    for (final code in SupportedLanguages.codes)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: compact ? 1 : 3),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text.rich(
                            TextSpan(text: _titles[code], locale: Locale(code)),
                            style: (compact ? context.text.titleLarge : context.text.headlineSmall)
                                ?.copyWith(color: AppPalette.onHeader),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                child: Column(
                  children: [
                    for (final code in SupportedLanguages.codes)
                      Padding(
                        padding: EdgeInsets.only(bottom: compact ? 10 : 14),
                        child: _LanguageButton(code: code, compact: compact, onTap: () => _choose(context, code)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({required this.code, required this.compact, required this.onTap});

  final String code;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: AppCard(
          onTap: onTap,
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: compact ? 12 : 20),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: p.primarySoft, borderRadius: AppRadius.tileAll),
                  child: Text(
                    code.toUpperCase(),
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: p.primaryStrong),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                // İri şriftdə ad ortadan bölünmür, sığana qədər kiçilir.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  // `locale`: ekran oxuyucusu adı həmin dilin səsi ilə deyir.
                  child: Text.rich(
                    TextSpan(text: SupportedLanguages.nativeNames[code], locale: Locale(code)),
                    style: context.text.titleLarge,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, color: p.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
