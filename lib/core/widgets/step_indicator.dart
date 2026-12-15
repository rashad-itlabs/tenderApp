import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_palette.dart';

/// Qeydiyyat axınının addımları (qradiyent başlıq üzərində).
class StepIndicator extends StatelessWidget {
  const StepIndicator({super.key, required this.labels, required this.current});

  final List<String> labels;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0)
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: i <= current ? AppColors.emerald300 : AppPalette.glassBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            _Step(index: i, label: labels[i], state: i < current ? _S.done : (i == current ? _S.active : _S.todo)),
          ],
        ],
      ),
    );
  }
}

enum _S { done, active, todo }

class _Step extends StatelessWidget {
  const _Step({required this.index, required this.label, required this.state});

  final int index;
  final String label;
  final _S state;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (state) {
      _S.done => (AppColors.emerald300, AppColors.emerald300, const Color(0xFF064E3B)),
      _S.active => (AppColors.white, AppColors.white, AppColors.blue700),
      _S.todo => (Colors.transparent, AppPalette.glassBorder, AppPalette.onHeaderFaint),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle, border: Border.all(color: border, width: 1.5)),
          child: state == _S.done
              ? Icon(Icons.check_rounded, size: 15, color: fg)
              : Text('${index + 1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: fg)),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: state == _S.todo ? AppPalette.onHeaderFaint : AppPalette.onHeader,
          ),
        ),
      ],
    );
  }
}
