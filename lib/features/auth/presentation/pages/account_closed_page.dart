import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/widgets/action_scroll_view.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/misc.dart';
import '../../../subscription/presentation/widgets/note_box.dart';
import '../bloc/auth/auth_bloc.dart';

/// Hesab silindi: serverin mətnləri, sonra giriş ekranı.
class AccountClosedPage extends StatefulWidget {
  const AccountClosedPage({super.key});

  @override
  State<AccountClosedPage> createState() => _AccountClosedPageState();
}

class _AccountClosedPageState extends State<AccountClosedPage> {
  /// Bir dəfə oxunur: ekran bağlananda mətnlər itməsin.
  late final _closed = context.read<AuthBloc>().state.closed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Column(
        children: [
          const GradientHeader(
            padding: EdgeInsets.only(bottom: 14),
            child: SizedBox(height: 56, child: Center(child: Wordmark(fontSize: 22, onHeader: true))),
          ),
          Expanded(
            child: ActionScrollView(
              actions: [
                AppButton(
                  label: l10n.commonClose,
                  onPressed: () => context.read<AuthBloc>().add(const AuthClosedSeen()),
                ),
              ],
              children: [
                const SizedBox(height: 26),
                const Center(child: IconBox(icon: Icons.lock_outline_rounded, size: 72, iconSize: 34)),
                const SizedBox(height: 18),
                Text(l10n.accountClosedTitle, textAlign: TextAlign.center, style: context.text.headlineSmall),
                if (_closed case final closed?) ...[
                  const SizedBox(height: 10),
                  Text(
                    closed.message,
                    textAlign: TextAlign.center,
                    style: context.text.bodyMedium?.copyWith(height: 1.5),
                  ),
                  if (closed.note.isNotEmpty) ...[const SizedBox(height: 18), NoteBox(text: closed.note)],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
