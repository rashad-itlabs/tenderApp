import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/misc.dart';

/// "Sənəd hazırlığında kömək" pəncərəsi. Göndərilərsə, qeydin mətnini qaytarır
/// (boş ola bilər), bağlanarsa — `null`.
Future<String?> showHelpRequestSheet(BuildContext context, {required String phone, required String email}) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _HelpRequestSheet(contact: [phone, email].where((e) => e.isNotEmpty).join(' · ')),
  );
}

class _HelpRequestSheet extends StatefulWidget {
  const _HelpRequestSheet({required this.contact});

  final String contact;

  @override
  State<_HelpRequestSheet> createState() => _HelpRequestSheetState();
}

class _HelpRequestSheetState extends State<_HelpRequestSheet> {
  var _note = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.page, 10, AppSpacing.page, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: SheetHandle()),
            const SizedBox(height: 16),
            Text(l10n.helpButton, style: context.text.headlineSmall),
            const SizedBox(height: 8),
            Text(l10n.helpBody(widget.contact), style: context.text.bodyMedium?.copyWith(height: 1.45)),
            const SizedBox(height: 16),
            AppTextField(
              label: l10n.helpNote,
              hint: l10n.helpNoteHint,
              textInputAction: TextInputAction.done,
              onChanged: (v) => _note = v,
            ),
            const SizedBox(height: 18),
            AppButton(
              label: l10n.helpSend,
              trailing: Icons.send_rounded,
              onPressed: () => Navigator.of(context).pop(_note.trim()),
            ),
          ],
        ),
      ),
    );
  }
}
