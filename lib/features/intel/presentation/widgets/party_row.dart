import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';

/// Satınalmanın bir tərəfi: sifarişçi, qalib, təchizatçı. Keçidi olan ad mavidir.
class PartyRow extends StatelessWidget {
  const PartyRow({super.key, required this.icon, required this.name, this.onTap});

  final IconData icon;
  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 17, color: p.textMuted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium?.copyWith(
                  fontSize: 13.5,
                  height: 1.3,
                  color: onTap == null ? p.textSecondary : p.primaryStrong,
                  fontWeight: onTap == null ? null : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
