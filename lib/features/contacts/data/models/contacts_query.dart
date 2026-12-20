import '../../../tenders/data/models/category_names.dart';
import '../../domain/entities/contacts_directory.dart';

const contactsViewNames = {
  ContactsView.organisations: '',
  ContactsView.people: 'people',
  ContactsView.between: 'between',
  ContactsView.opened: 'opened',
};

/// Filtrləri və açılan sətri API parametrlərinə çevirir.
abstract final class ContactsQuery {
  static Map<String, String> list(ContactsFilter f, int page) {
    final filtered = f.view == ContactsView.organisations || f.view == ContactsView.people;
    return {
      if (f.view != ContactsView.organisations) 'view': contactsViewNames[f.view]!,
      // "Bu gün açdıqlarım"da axtarış, vasitəçilərdə isə qalan şərtlər yoxdur.
      if (f.view != ContactsView.opened && f.query.isNotEmpty) 'q': f.query,
      if (filtered) ...{
        'category': ?f.mine ? 'mine' : f.category?.apiName,
        'active': ?switch (f.activity) {
          null => null,
          ContactsActivity.open => 'open',
          ContactsActivity.quarter => '90',
          ContactsActivity.year => '365',
        },
        'sort': ?switch (f.sort) {
          ContactsSort.mostActive => null,
          ContactsSort.openTenders => 'open',
          ContactsSort.recent => 'recent',
          ContactsSort.name => 'name',
        },
      },
      if (f.view == ContactsView.people && f.onlyNew) 'new': '1',
      'page': '$page',
    };
  }

  static Map<String, Object> open(ContactRow row) => switch (row) {
        OrganisationRow(:final key) => {'key': key},
        PersonRow(:final id) => {'person': id},
        BetweenRow(:final id) => {'between': id},
      };
}
