import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/status_badge.dart';
import '../bloc/splash_bloc.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SplashBloc>()..add(const SplashStarted()),
      child: BlocListener<SplashBloc, SplashState>(
        listenWhen: (prev, curr) => curr.destination != null && prev.destination != curr.destination,
        listener: (context, state) => context.go(switch (state.destination!) {
          SplashDestination.language => AppRoutes.language,
          SplashDestination.onboarding => AppRoutes.onboarding,
          SplashDestination.login => AppRoutes.login,
          SplashDestination.home => AppRoutes.home,
        }),
        child: const _SplashView(),
      ),
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    final header = context.palette.headerGradient;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: header.colors,
              stops: header.stops,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const Expanded(child: Center(child: _Brand())),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 1600),
                  curve: Curves.easeInOut,
                  builder: (_, value, _) => SizedBox(
                    width: 140,
                    child: AppProgressBar(value: value, height: 4, onColor: true),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const LiveDot(),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        context.l10n.liveIntegration,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: AppPalette.onHeaderMuted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(scale: .9 + .1 * t, child: child),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 104,
            height: 104,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                _Ring(size: 360, dashed: true),
                _Ring(size: 260),
                _Ring(size: 170),
                AppLogo(size: 104, inverted: true),
              ],
            ),
          ),
          const SizedBox(height: 30),
          const Wordmark(fontSize: 44, onHeader: true),
          const SizedBox(height: 8),
          Text(
            context.l10n.appTagline,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.4,
              color: AppPalette.onHeaderMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Loqonun ətrafındakı halqalar; kəsik-kəsik olanı yavaş fırlanır.
class _Ring extends StatefulWidget {
  const _Ring({required this.size, this.dashed = false});

  final double size;
  final bool dashed;

  @override
  State<_Ring> createState() => _RingState();
}

class _RingState extends State<_Ring> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 40));
    if (widget.dashed) _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ring = widget.dashed
        ? RotationTransition(
            turns: _controller,
            child: CustomPaint(size: Size.square(widget.size), painter: _DashedCirclePainter()),
          )
        : Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: .2), width: 1.2),
            ),
          );
    return OverflowBox(
      maxWidth: widget.size,
      maxHeight: widget.size,
      child: IgnorePointer(child: ring),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final radius = size.width / 2;
    final center = size.center(Offset.zero);
    const dashes = 90;
    const sweep = math.pi * 2 / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius), i * sweep, sweep * .55, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
