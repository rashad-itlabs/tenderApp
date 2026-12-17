import 'package:flutter/material.dart';

import '../extensions/context_x.dart';

/// Filtr pəncərəsinin bir bölməsi: başlıq və seçimlər.
class FilterSection extends StatelessWidget {
  const FilterSection({super.key, required this.title, required this.child, this.trailing});

  final String title;
  final String? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(context.upper(title), style: context.text.labelSmall)),
              if (trailing != null)
                Text(trailing!, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: context.palette.primary)),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class ChipWrap extends StatelessWidget {
  const ChipWrap({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(spacing: 8, runSpacing: 8, children: children);
}
