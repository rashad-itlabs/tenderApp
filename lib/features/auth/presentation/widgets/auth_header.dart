import 'package:flutter/material.dart';

import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/step_indicator.dart';

/// Qeydiyyat addımlarının ortaq başlığı: geri, başlıq, "1 / 3" və addım göstəricisi.
class RegistrationStepsHeader extends StatelessWidget {
  const RegistrationStepsHeader({
    super.key,
    required this.title,
    required this.step,
    required this.labels,
    this.onBack,
    this.action,
  });

  final String title;

  /// 0-dan başlayır.
  final int step;
  final List<String> labels;
  final VoidCallback? onBack;

  /// Verilərsə, "1 / 3" əvəzinə göstərilir (məs. "Keç").
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return GradientHeader(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          HeaderAppBar(
            title: title,
            onBack: onBack,
            actions: [
              action ??
                  Text(
                    '${step + 1} / ${labels.length}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: StepIndicator(labels: labels, current: step),
          ),
        ],
      ),
    );
  }
}
