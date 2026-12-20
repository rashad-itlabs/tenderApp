import 'package:flutter_test/flutter_test.dart';
import 'package:tender/features/account/data/account_model.dart';
import 'package:tender/features/contacts/data/models/contacts_query.dart';
import 'package:tender/features/contacts/data/models/directory_json.dart';
import 'package:tender/features/contacts/domain/entities/contacts_directory.dart';
import 'package:tender/features/tenders/data/models/contacts_json.dart';
import 'package:tender/features/tenders/domain/entities/tender_category.dart';

// Cavabların forması serverin kodundandır (app/contacts_section.py, app/mobile_api.py).
const _facts = {'open': 1, 'people': 5, 'new': 2, 'between': 1};

void main() {
  group('ContactsQuery', () {
    test('boş filtr', () => expect(ContactsQuery.list(const ContactsFilter(), 1), {'page': '1'}));

    const all = ContactsFilter(
      query: 'məktəb',
      category: CategoryCode.construction,
      activity: ContactsActivity.quarter,
      sort: ContactsSort.recent,
    );

    test('təşkilatlar və şəxslər bütün şərtləri göndərir', () {
      final common = {'q': 'məktəb', 'category': 'Tikinti və Təmir', 'active': '90', 'sort': 'recent', 'page': '2'};
      expect(ContactsQuery.list(all, 2), common);
      expect(
        ContactsQuery.list(all.withView(ContactsView.people).copyWith(onlyNew: true), 2),
        {...common, 'view': 'people', 'new': '1'},
      );
    });

    test('vasitəçilərdə yalnız axtarış var, açılanlarda heç nə', () {
      expect(ContactsQuery.list(all.withView(ContactsView.between), 1), {'view': 'between', 'q': 'məktəb', 'page': '1'});
      expect(ContactsQuery.list(all.withView(ContactsView.opened), 1), {'view': 'opened', 'page': '1'});
    });

    test('öz kateqoriyaları', () {
      expect(ContactsQuery.list(const ContactsFilter(mine: true), 1), {'category': 'mine', 'page': '1'});
    });

    test('"yeni" şərti başqa bölməyə keçmir', () {
      const people = ContactsFilter(view: ContactsView.people, onlyNew: true);
      expect(people.withView(ContactsView.organisations).onlyNew, isFalse);
    });

    test('açılan sətir', () {
      expect(ContactsQuery.open(const OrganisationRow(key: 'A & B', name: 'A', people: 1, tenders: 1)), {'key': 'A & B'});
      expect(
        ContactsQuery.open(const PersonRow(id: 7, organisationKey: 'A', organisation: 'A', tenders: 1)),
        {'person': 7},
      );
      expect(ContactsQuery.open(const BetweenRow(id: 9, count: 3, organisations: 'A', tenders: 1)), {'between': 9});
    });
  });

  group('DirectoryJson', () {
    test('pullu hesab: üç cür sətir', () {
      final page = DirectoryJson.page(const {
        'ok': true,
        'ready': true,
        'facts': _facts,
        'used': 3,
        'limit': 50,
        'refusal': null,
        'filters': {'view': 'people', 'q': '', 'category': ''},
        'total': 30,
        'page': 1,
        'pages': 2,
        'items': [
          {
            'what': 'organisation', 'key': 'NÜMUNƏ', 'name': 'Nümunə məktəb', 'voen': '', 'category': 'Tikinti və Təmir', //
            'people': 2, 'tenders': 12, 'open': 1, 'last': '2026-12-10', 'opened': true,
          },
          {
            'what': 'person', 'id': 7, 'key': 'NÜMUNƏ', 'position': '', 'name': '', 'organisation': 'Nümunə məktəb', //
            'category': '', 'tenders': 2, 'last': '2026-12-05', 'opened': false,
          },
          {
            'what': 'between', 'id': 9, 'position': 'Mütəxəssis', 'count': 4, 'organisations': 'A, B və daha 2', //
            'tenders': 5, 'last': '', 'opened': false,
          },
          {'what': 'yeni növ'},
        ],
      });
      expect((page.access.paid, page.view, page.used, page.limit, page.hasMore), (true, ContactsView.people, 3, 50, true));
      expect(page.facts, (withOpenTender: 1, people: 5, newPeople: 2, between: 1));
      expect(page.items, [
        OrganisationRow(
          key: 'NÜMUNƏ',
          name: 'Nümunə məktəb',
          category: CategoryCode.construction,
          people: 2,
          tenders: 12,
          openTenders: 1,
          lastTender: DateTime(2026, 12, 10),
          opened: true,
        ),
        PersonRow(
          id: 7,
          organisationKey: 'NÜMUNƏ',
          organisation: 'Nümunə məktəb',
          tenders: 2,
          lastTender: DateTime(2026, 12, 5),
        ),
        const BetweenRow(id: 9, count: 4, organisations: 'A, B və daha 2', position: 'Mütəxəssis', tenders: 5),
      ]);
    });

    test('paketsiz hesab: yalnız rəqəmlər və imtina', () {
      final page = DirectoryJson.page(const {
        'ok': true, 'ready': true, 'facts': _facts, 'used': 0, 'limit': 0, 'filters': null, //
        'items': <Object>[], 'total': 3, 'page': 1, 'pages': 1,
        'refusal': {'state': 'none', 'message': 'Paketlə görəcəksiniz', 'note': '5 nəfər', 'url': '/my-account#plans', 'link': 'Paket seç'},
      });
      expect((page.access.paid, page.total, page.items.length), (false, 3, 0));
      expect((page.refusal!.message, page.refusal!.needsPlan), ('Paketlə görəcəksiniz', true));
    });

    test('limit bitib, siyahı isə açıqdır; adminin limiti yoxdur', () {
      final page = DirectoryJson.page(const {
        'facts': _facts, 'used': 50, 'limit': 50, 'filters': {'view': ''}, 'items': <Object>[], //
        'refusal': {'state': 'limit', 'message': 'Bu gün 50 təşkilat açmısınız', 'note': '', 'url': '', 'link': ''},
      });
      expect((page.access.paid, page.refusal!.needsPlan), (true, false));
      expect(DirectoryJson.page(const {'limit': null, 'filters': {'view': ''}}).limit, isNull);
    });
  });

  test('açılan təşkilat: profil yalnız serverdə varsa', () {
    const people = [
      {'name': 'Aygün Əliyeva', 'phone': '', 'email': '', 'tenders': 2, 'last': '05.12.2026'},
    ];
    final opened = ContactsJson.opened(const {
      'people': people, 'organisations': <Object>[], 'key': 'NÜMUNƏ', 'url': '/buyers/profile?key=N', 'used': 4, 'limit': 50, //
    });
    expect((opened.buyerKey, opened.used), ('NÜMUNƏ', 4));
    expect((opened.contacts.single.tenders, opened.contacts.single.lastTender), (2, '05.12.2026'));

    final between = ContactsJson.opened(const {'people': people, 'organisations': ['A', 'B'], 'key': '', 'url': ''});
    expect(between.buyerKey, isNull);
    expect(between.organisations, ['A', 'B']);
  });

  test('bölmə serverin "features.contacts" açarı ilə açılır', () {
    expect(AccountModel.fromJson(const {'features': {'contacts': true}}).sections.contacts, isTrue);
    expect(AccountModel.fromJson(const {'features': {'intel': true}}).sections.contacts, isFalse);
  });
}
