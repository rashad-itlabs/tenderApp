import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/widgets/filter_section.dart';
import '../../../intel/presentation/widgets/filter_sheet_frame.dart';
import '../../../market/presentation/widgets/category_choice.dart';
import '../../domain/entities/contacts_directory.dart';
import '../contacts_labels.dart';

Future<ContactsFilter?> showContactsFilterSheet(BuildContext context, ContactsFilter current, {required bool hasMine}) =>
    showFilterSheet(context, _ContactsFilterSheet(current: current, hasMine: hasMine));

class _ContactsFilterSheet extends StatefulWidget {
  const _ContactsFilterSheet({required this.current, required this.hasMine});

  final ContactsFilter current;
  final bool hasMine;

  @override
  State<_ContactsFilterSheet> createState() => _ContactsFilterSheetState();
}

class _ContactsFilterSheetState extends State<_ContactsFilterSheet> {
  late ContactsFilter _draft = widget.current;

  void _set(ContactsFilter draft) => setState(() => _draft = draft);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FilterSheetFrame(
      onClear: () => _set(
        _draft.copyWith(sort: ContactsSort.mostActive, category: () => null, mine: false, activity: () => null),
      ),
      onApply: () => Navigator.of(context).pop(_draft),
      children: [
        FilterSection(
          title: l10n.sortTitle,
          child: ChoiceChips(
            values: ContactsSort.values,
            selected: _draft.sort,
            label: (v) => v.label(l10n),
            onSelected: (v) => _set(_draft.copyWith(sort: v)),
          ),
        ),
        FilterSection(
          title: l10n.contactsActivity,
          child: ChoiceChips<ContactsActivity?>(
            values: const [null, ...ContactsActivity.values],
            selected: _draft.activity,
            label: (v) => v?.label(l10n) ?? l10n.commonAll,
            onSelected: (v) => _set(_draft.copyWith(activity: () => v)),
          ),
        ),
        CategoryChoiceSection(
          value: (mine: _draft.mine, code: _draft.category),
          hasMine: widget.hasMine,
          onChanged: (v) => _set(_draft.copyWith(mine: v.mine, category: () => v.code)),
        ),
      ],
    );
  }
}
