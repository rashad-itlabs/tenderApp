import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/entities/contacts_directory.dart';

extension ContactsViewUi on ContactsView {
  String label(AppLocalizations l10n) => switch (this) {
        ContactsView.organisations => l10n.contactsTabOrganisations,
        ContactsView.people => l10n.contactsTabPeople,
        ContactsView.between => l10n.contactsTabBetween,
        ContactsView.opened => l10n.contactsTabOpened,
      };

  /// Siyahıdakı sətirlərin sayı.
  String count(AppLocalizations l10n, int total) => switch (this) {
        ContactsView.organisations => l10n.organisationsCount(total),
        ContactsView.people => l10n.peopleCount(total),
        ContactsView.between => l10n.contactsBetweenCount(total),
        ContactsView.opened => l10n.contactsOpenedCount(total),
      };
}

extension ContactsActivityUi on ContactsActivity {
  String label(AppLocalizations l10n) => switch (this) {
        ContactsActivity.open => l10n.contactsWithOpen,
        ContactsActivity.quarter => l10n.contactsActiveQuarter,
        ContactsActivity.year => l10n.contactsActiveYear,
      };
}

extension ContactsSortUi on ContactsSort {
  String label(AppLocalizations l10n) => switch (this) {
        ContactsSort.mostActive => l10n.contactsSortActive,
        ContactsSort.openTenders => l10n.contactsSortOpen,
        ContactsSort.recent => l10n.contactsSortRecent,
        ContactsSort.name => l10n.sortName,
      };
}

extension ContactRowUi on ContactRow {
  /// "5 şəxs · 120 tender, 3 açıq"
  String summary(AppLocalizations l10n) => switch (this) {
        OrganisationRow(:final people, :final openTenders) => [
            l10n.peopleCount(people),
            [l10n.tenderCount(tenders), if (openTenders > 0) l10n.contactsOpenTenders(openTenders)].join(', '),
          ].join(' · '),
        PersonRow() => l10n.tenderCount(tenders),
        BetweenRow(:final count) => [l10n.organisationsCount(count), l10n.tenderCount(tenders)].join(' · '),
      };
}

extension ContactsLimitUi on AppLocalizations {
  /// "Bu gün açılıb: 3 / 50"
  String usedToday(int used, int? limit) => contactsUsed(limit == null ? '$used' : '$used / $limit');
}
