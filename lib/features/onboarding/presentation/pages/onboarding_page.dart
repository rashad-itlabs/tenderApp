import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/status_badge.dart';
import '../bloc/onboarding_bloc.dart';
import '../widgets/onboarding_art.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OnboardingBloc>(),
      child: BlocListener<OnboardingBloc, OnboardingState>(
        listenWhen: (prev, curr) => curr.exit != null && prev.exit != curr.exit,
        listener: (context, state) =>
            context.go(state.exit == OnboardingExit.login ? AppRoutes.login : AppRoutes.register),
        child: const _OnboardingView(),
      ),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next(OnboardingState state) {
    if (state.isLast) {
      context.read<OnboardingBloc>().add(const OnboardingFinished(toLogin: false));
    } else {
      _pages.nextPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final bloc = context.read<OnboardingBloc>();
    // Dil seçimindən gəlib: ora qayıtmaq olar.
    final canPop = context.canPop();

    final slides = [
      _Slide(eyebrow: l10n.onbEyebrow1, title: l10n.onbTitle1, highlight: l10n.onbHighlight1, body: l10n.onbBody1, art: const LiveTendersArt(), showStats: true),
      _Slide(eyebrow: l10n.onbEyebrow2, title: l10n.onbTitle2, highlight: l10n.onbHighlight2, body: l10n.onbBody2, art: const CategoriesArt()),
      _Slide(eyebrow: l10n.onbEyebrow3, title: l10n.onbTitle3, highlight: l10n.onbHighlight3, body: l10n.onbBody3, art: const CountdownArt()),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<OnboardingBloc, OnboardingState>(
            builder: (context, state) => Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(canPop ? 8 : AppSpacing.page, 8, 8, 4),
                  child: Row(
                    children: [
                      if (canPop) ...[
                        IconButton(
                          onPressed: () => context.pop(),
                          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const SizedBox(width: 4),
                      ],
                      _Dots(count: OnboardingState.pageCount, index: state.page),
                      const Spacer(),
                      TextButton(
                        onPressed: () => bloc.add(const OnboardingFinished(toLogin: true)),
                        child: Text(l10n.commonSkip),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: slides.length,
                    onPageChanged: (i) => bloc.add(OnboardingPageChanged(i)),
                    itemBuilder: (_, i) => slides[i],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 6),
                  child: AppButton(
                    label: state.isLast ? l10n.onbStart : l10n.commonNext,
                    trailing: Icons.arrow_forward_rounded,
                    onPressed: () => _next(state),
                  ),
                ),
                TextButton(
                  onPressed: () => bloc.add(const OnboardingFinished(toLogin: true)),
                  child: Text.rich(
                    TextSpan(
                      text: '${l10n.onbHaveAccount} ',
                      style: TextStyle(color: p.textSecondary, fontWeight: FontWeight.w600),
                      children: [TextSpan(text: l10n.onbLogin, style: TextStyle(color: p.primary, fontWeight: FontWeight.w800))],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.only(right: 6),
            width: i == index ? 24 : 7,
            height: 7,
            decoration: BoxDecoration(
              gradient: i == index ? p.primaryGradient : null,
              color: i == index ? null : p.border,
              borderRadius: AppRadius.pillAll,
            ),
          ),
      ],
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.eyebrow,
    required this.title,
    required this.highlight,
    required this.body,
    required this.art,
    this.showStats = false,
  });

  final String eyebrow;
  final String title;
  final String highlight;
  final String body;
  final Widget art;
  final bool showStats;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 8, AppSpacing.page, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          art,
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: p.primarySoft,
              borderRadius: AppRadius.pillAll,
              border: Border.all(color: p.primarySoftBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const LiveDot(size: 7),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    context.upper(eyebrow),
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: .8, color: p.primaryStrong),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text.rich(
            TextSpan(
              text: '$title ',
              children: [
                TextSpan(
                  text: highlight,
                  style: TextStyle(
                    color: p.primary,
                    decoration: TextDecoration.underline,
                    decorationColor: p.primarySoftBorder,
                    decorationThickness: 3,
                  ),
                ),
              ],
            ),
            style: context.text.displaySmall?.copyWith(height: 1.18),
          ),
          const SizedBox(height: 12),
          Text(body, style: context.text.bodyLarge?.copyWith(color: p.textSecondary, height: 1.5)),
          if (showStats) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                _Stat(value: l10n.statFreeValue, label: l10n.statFree, color: p.textPrimary),
                _Stat(value: l10n.statCardValue, label: l10n.statCard, color: p.primary),
                _Stat(value: l10n.statFieldsValue, label: l10n.statFields, color: p.success),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: color, letterSpacing: -.4)),
          const SizedBox(height: 2),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
        ],
      ),
    );
  }
}
