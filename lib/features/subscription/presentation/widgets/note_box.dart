import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';

/// Paket və ödəniş ekranlarında qısa qeyd: yaşıl — qalan günlər itmir, boz — məlumat.
class NoteBox extends StatelessWidget {
  const NoteBox({super.key, required this.text, this.icon = Icons.info_outline_rounded, this.positive = false});

  final String text;
  final IconData icon;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = positive ? p.success : p.textSecondary;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: positive ? p.successSoft : p.surfaceMuted,
        borderRadius: AppRadius.tileAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: context.text.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
