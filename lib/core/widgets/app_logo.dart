import 'package:flutter/material.dart';

import '../extensions/context_x.dart';
import '../theme/app_colors.dart';
import '../theme/app_palette.dart';

/// Yuvarlaq kvadrat içində "əl sıxma" nişanı.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 44, this.inverted = false});

  final double size;

  /// Qradiyent fon üzərində: ağ fon, mavi ikon.
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .29),
        color: inverted ? AppColors.white : null,
        gradient: inverted
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.blue500, AppColors.blue700],
              ),
        boxShadow: inverted
            ? [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: size * .4, offset: Offset(0, size * .18), spreadRadius: -size * .12)]
            : p.primaryShadow,
      ),
      child: Icon(
        Icons.handshake_rounded,
        size: size * .56,
        color: inverted ? AppColors.blue700 : AppColors.white,
      ),
    );
  }
}

/// "Tender.az" yazısı; ".az" aksent rəngində.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.fontSize = 21, this.onHeader = false});

  final double fontSize;
  final bool onHeader;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'Tender'),
          TextSpan(
            text: '.az',
            style: TextStyle(color: onHeader ? AppColors.blue300 : p.primary),
          ),
        ],
      ),
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: -fontSize * .02,
        height: 1.1,
        color: onHeader ? AppPalette.onHeader : p.textPrimary,
      ),
    );
  }
}
