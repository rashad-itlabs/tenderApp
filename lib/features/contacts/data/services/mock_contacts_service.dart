import 'dart:math';

import '../../../../core/constants/app_constants.dart';
import '../../../intel/domain/entities/intel.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../../tenders/domain/entities/tender_contacts.dart';
import '../../domain/entities/contacts_directory.dart';
import 'contacts_service.dart';

/// Uydurma təşkilatlar və şəxslər (USE_MOCKS və testlər).
class MockContactsService implements ContactsService {
  static const _pageSize = 25;
  static const _perDay = 50;
  static const _mine = {CategoryCode.construction, CategoryCode.it};

  static const _places = ['Nümunə', 'Sınaq', 'Örnək', 'Misal', 'Təcrübə', 'Sadə'];
  static const _kinds = ['Şəhər İdarəsi', 'Təhsil Mərkəzi', 'Klinikası PHŞ', 'Nəqliyyat İdarəsi', 'Su İdarəsi', 'Rayon Məktəbi'];
  static const _positions = ['Satınalma üzrə mütəxəssis', 'Baş mühasib', null, 'Hüquqşünas', 'Təchizat şöbəsinin müdiri'];
  static const _names = ['Aytən Quliyeva', 'Elçin Məmmədov', 'Nigar Həsənova', 'Tural Səfərov', 'Leyla Kərimova'];

  static final _today = DateTime.now();
  static final List<OrganisationRow> _organisations = _generate();
  static final List<PersonRow> _people = [
    for (final (i, o) in _organisations.indexed)
      for (var n = 0; n < o.people; n++)
        PersonRow(
          id: i * 10 + n + 1,
          organisationKey: o.key,
          organisation: o.name,
          position: _positions[(i + n) % _positions.length],
          category: o.category,
          tenders: max(1, o.tenders ~/ (n + 2)),
          lastTender: o.lastTender,
        ),
  ];
  static final List<BetweenRow> _between = [
    for (var i = 0; i < 3; i++)
      BetweenRow(
        id: 900 + i,
        count: 4 + i,
        organisations: '${_organisations[i].name}, ${_organisations[i + 1].name} və daha ${2 + i}',
        position: _positions[i],
        tenders: 12 - i,
        lastTender: _today.subtract(Duration(days: 3 + i)),
      ),
  ];

  final Set<String> _opened = {};

  static List<OrganisationRow> _generate() {
    final r = Random(3);
    final rows = [
      for (final (i, kind) in _kinds.indexed)
        for (final (n, place) in _places.indexed)
          OrganisationRow(
            key: '$place $kind',
            name: '$place $kind',
            voen: '${1300000000 + (i * 10 + n) * 7919}',
            category: CategoryCode.values[r.nextInt(CategoryCode.values.length)],
            people: 1 + r.nextInt(4),
            tenders: 2 + r.nextInt(140),
            openTenders: max(0, r.nextInt(6) - 2),
            lastTender: _today.subtract(Duration(days: r.nextInt(500))),
          ),
    ];
    return rows..sort((a, b) => b.tenders.compareTo(a.tenders));
  }

  static bool _isNew(PersonRow p) => p.id % 7 == 0;

  bool _fits(OrganisationRow o, ContactsFilter f) =>
      (o.name.toLowerCase().contains(f.query.toLowerCase()) || o.voen!.startsWith(f.query)) &&
      (f.mine ? _mine.contains(o.category) : f.category == null || o.category == f.category) &&
      switch (f.activity) {
        null => true,
        ContactsActivity.open => o.openTenders > 0,
        ContactsActivity.quarter => _today.difference(o.lastTender!).inDays <= 90,
        ContactsActivity.year => _today.difference(o.lastTender!).inDays <= 365,
      };

  List<OrganisationRow> _found(ContactsFilter f) => _organisations.where((o) => _fits(o, f)).toList()
    ..sort((a, b) => switch (f.sort) {
          ContactsSort.mostActive => b.tenders.compareTo(a.tenders),
          ContactsSort.openTenders => b.openTenders.compareTo(a.openTenders),
          ContactsSort.recent => b.lastTender!.compareTo(a.lastTender!),
          ContactsSort.name => a.name.compareTo(b.name),
        });

  ContactRow _marked(ContactRow row) {
    if (!_opened.contains(row.openKey)) return row;
    return switch (row) {
      OrganisationRow() => OrganisationRow(
          key: row.key,
          name: row.name,
          voen: row.voen,
          category: row.category,
          people: row.people,
          tenders: row.tenders,
          openTenders: row.openTenders,
          lastTender: row.lastTender,
          opened: true,
        ),
      PersonRow() => PersonRow(
          id: row.id,
          organisationKey: row.organisationKey,
          organisation: row.organisation,
          name: _names[row.id % _names.length],
          position: row.position,
          category: row.category,
          tenders: row.tenders,
          lastTender: row.lastTender,
          opened: true,
        ),
      BetweenRow() => BetweenRow(
          id: row.id,
          count: row.count,
          organisations: row.organisations,
          position: row.position,
          tenders: row.tenders,
          lastTender: row.lastTender,
          opened: true,
        ),
    };
  }

  @override
  Future<ContactsPage> fetchContacts(ContactsFilter f, int page) async {
    await Future<void>.delayed(AppConstants.mockLatency);
    final organisations = _found(f);
    final keys = {for (final o in organisations) o.key};
    final List<ContactRow> rows = switch (f.view) {
      ContactsView.organisations => organisations,
      ContactsView.people => _people.where((p) => keys.contains(p.organisationKey) && (!f.onlyNew || _isNew(p))).toList(),
      ContactsView.between => _between,
      ContactsView.opened => [..._organisations, ..._between].where((row) => _opened.contains(row.openKey)).toList(),
    };
    return ContactsPage(
      items: rows.skip((page - 1) * _pageSize).take(_pageSize).map(_marked).toList(),
      total: rows.length,
      page: page,
      pages: max(1, (rows.length / _pageSize).ceil()),
      access: const IntelAccess(paid: true, freeDays: 0),
      view: f.view,
      facts: facts,
      used: _opened.length,
      limit: _perDay,
    );
  }

  static ContactsFacts get facts => (
        withOpenTender: _organisations.where((o) => o.openTenders > 0).length,
        people: _people.length,
        newPeople: _people.where(_isNew).length,
        between: _between.length,
      );

  static TenderContact _contact(int id, {String? position, int tenders = 1}) => TenderContact(
        name: _names[id % _names.length],
        position: position,
        phone: '+99412555${(1000 + id).toString().padLeft(4, '0')}',
        phoneLabel: '+994 12 555 ${(1000 + id) ~/ 100} ${((1000 + id) % 100).toString().padLeft(2, '0')}',
        phoneExt: id.isEven ? '10$id' : null,
        email: 'elaqe$id@example.test',
        tenders: tenders,
        lastTender: '05.12.2026',
      );

  @override
  Future<ContactsAnswer> open(ContactRow row) async {
    await Future<void>.delayed(AppConstants.mockLatency);
    _opened.add(row.openKey);
    if (row is BetweenRow) {
      return ContactsOpened(
        [_contact(row.id, position: row.position, tenders: row.tenders)],
        organisations: [for (final o in _organisations.take(row.count)) o.name],
        used: _opened.length,
      );
    }
    final own = _people.where((p) => p.organisationKey == row.openKey).toList();
    // Seçilmiş şəxs birinci gəlir.
    if (row is PersonRow) own.sort((a, b) => (a.id == row.id ? 0 : 1) - (b.id == row.id ? 0 : 1));
    return ContactsOpened(
      [for (final p in own) _contact(p.id, position: p.position, tenders: p.tenders)],
      buyerKey: row.openKey,
      used: _opened.length,
    );
  }
}
