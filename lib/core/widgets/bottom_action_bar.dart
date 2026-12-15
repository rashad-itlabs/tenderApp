import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../extensions/context_x.dart';

/// Səhifənin altında sabit düymələr sahəsi (yuxarıdan yumşaq keçidlə).
/// `Scaffold(extendBody: true, bottomNavigationBar: BottomActionBar(...))` ilə istifadə olunur.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bg = context.palette.background;
    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bg.withValues(alpha: 0), bg],
          stops: const [0, .32],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 26, 20, math.max(bottom, 16)),
        child: child,
      ),
    );
  }
}
