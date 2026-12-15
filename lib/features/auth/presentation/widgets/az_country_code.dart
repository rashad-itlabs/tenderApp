import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';

/// Telefon sahəsinin önündəki ölkə kodu.
class AzCountryCode extends StatelessWidget {
  const AzCountryCode({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('🇦🇿', style: TextStyle(fontSize: 16)),
        const SizedBox(width: 6),
        Text('+994', style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: p.textPrimary)),
        const SizedBox(width: 10),
        Container(width: 1, height: 22, color: p.border),
      ],
    );
  }
}
