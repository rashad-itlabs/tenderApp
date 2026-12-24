import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';

/// Qısa ekran: məzmun yuxarıda, düymələr ən aşağıda. Yer çatmayanda (kiçik telefon,
/// iri şrift, açıq klaviatura) hamısı birlikdə sürüşür, düymə gizli qalmır.
class ActionScrollView extends StatelessWidget {
  const ActionScrollView({super.key, required this.children, required this.actions});

  final List<Widget> children;

  /// Aşağıdakı düymələr, yuxarıdan aşağıya.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.page,
              22,
              AppSpacing.page,
              math.max(MediaQuery.paddingOf(context).bottom, 16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...children,
                const SizedBox(height: 24),
                const Spacer(),
                for (final (i, action) in actions.indexed) ...[
                  if (i > 0) const SizedBox(height: 10),
                  action,
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
