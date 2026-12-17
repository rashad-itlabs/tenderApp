import 'package:flutter/material.dart';

import '../extensions/context_x.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';

/// Başlıqda axtarış sahəsinin yanındakı filtr düyməsi; [count] — seçilmiş şərtlərin sayı.
class FilterButton extends StatelessWidget {
  const FilterButton({super.key, required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      backgroundColor: AppColors.red500,
      offset: const Offset(-2, 2),
      child: Material(
        color: p.surface,
        borderRadius: AppRadius.inputAll,
        child: InkWell(
          borderRadius: AppRadius.inputAll,
          onTap: onTap,
          child: SizedBox(
            width: 50,
            height: 50,
            child: Icon(Icons.tune_rounded, color: p.primary),
          ),
        ),
      ),
    );
  }
}
