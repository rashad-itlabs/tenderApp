import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';

enum DeletionBoxTone { erase, keep, warning }

/// Silmə ekranının rəngli bloku: "Silinəcək" və "Qalacaq" siyahıları, sarı xəbərdarlıq.
class DeletionBox extends StatelessWidget {
  const DeletionBox({super.key, required this.tone, required this.lines, this.title});

  final DeletionBoxTone tone;

  /// Başlıq varsa, sətirlər siyahı kimi göstərilir.
  final String? title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (background, color, icon) = switch (tone) {
      DeletionBoxTone.erase => (p.dangerSoft, p.danger, Icons.delete_outline_rounded),
      DeletionBoxTone.keep => (p.successSoft, p.success, Icons.check_circle_outline_rounded),
      DeletionBoxTone.warning => (p.warningSoft, p.warning, Icons.warning_amber_rounded),
    };
    final body = context.text.bodyMedium?.copyWith(color: p.textPrimary, height: 1.45);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(color: background, borderRadius: AppRadius.tileAll),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title case final title?) Text(title, style: context.text.titleSmall?.copyWith(color: color)),
                for (final line in lines)
                  if (title == null)
                    Text(line, style: body)
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('•', style: body),
                          const SizedBox(width: 8),
                          Expanded(child: Text(line, style: body)),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
