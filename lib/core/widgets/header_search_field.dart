import 'package:flutter/material.dart';

import '../extensions/context_x.dart';
import '../theme/app_dimens.dart';

/// Qradiyent başlıq içində ağ axtarış sahəsi.
class HeaderSearchField extends StatelessWidget {
  const HeaderSearchField({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onTap,
    this.trailing,
    this.readOnly = false,
    this.focusNode,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool readOnly;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      height: 50,
      padding: const EdgeInsets.only(left: 14, right: 8),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: AppRadius.inputAll,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .28), blurRadius: 24, offset: const Offset(0, 10), spreadRadius: -12)],
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, size: 22, color: p.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              readOnly: readOnly,
              onTap: onTap,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: p.textPrimary),
              decoration: InputDecoration.collapsed(
                hintText: hint,
                hintStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: p.textMuted),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
