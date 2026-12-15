import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';

/// Qradiyent başlıq üzərində baş hərflərlə dairəvi avatar.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.initials, this.size = 50});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppPalette.glass,
        border: Border.all(color: Colors.white.withValues(alpha: .45), width: 2),
      ),
      child: Text(
        initials,
        style: TextStyle(fontSize: size * .34, fontWeight: FontWeight.w800, color: AppColors.white, letterSpacing: .5),
      ),
    );
  }
}
