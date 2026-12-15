import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';

/// Hər iki təsdiq bitib, hesabı tender.az əməkdaşı yoxlayır.
Future<void> showApprovalPendingDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final l10n = dialogContext.l10n;
      return AlertDialog(
        title: Text(l10n.approvalPendingTitle),
        content: Text(l10n.approvalPendingBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.commonOk)),
        ],
      );
    },
  );
}
