import '../../../../core/utils/json_x.dart';
import '../../../intel/domain/entities/intel.dart';
import '../../../tenders/data/models/category_names.dart';
import '../../../tenders/data/models/contacts_json.dart';
import '../../domain/entities/contacts_directory.dart';
import 'contacts_query.dart';

/// `GET /api/mobile/contacts` cavabını oxuyur.
abstract final class DirectoryJson {
  static ContactsPage page(Json json) {
    final facts = json.object('facts') ?? const {};
    // Paketsiz hesaba server filtrləri və sətirləri göndərmir, yalnız ümumi rəqəmləri.
    final filters = json.object('filters');
    return ContactsPage(
      items: json.objects('items').map(_row).nonNulls.toList(growable: false),
      total: json.integer('total') ?? 0,
      page: json.integer('page') ?? 1,
      pages: json.integer('pages') ?? 1,
      access: IntelAccess(paid: filters != null, freeDays: 0),
      ready: json['ready'] != false,
      view: _view(filters?.text('view')),
      facts: (
        withOpenTender: facts.integer('open') ?? 0,
        people: facts.integer('people') ?? 0,
        newPeople: facts.integer('new') ?? 0,
        between: facts.integer('between') ?? 0,
      ),
      used: json.integer('used') ?? 0,
      limit: json.integer('limit'),
      refusal: ContactsJson.refusal(json.object('refusal')),
    );
  }

  /// `null` — tətbiqin tanımadığı sətir.
  static ContactRow? _row(Json row) {
    final tenders = row.integer('tenders') ?? 0;
    final last = DateTime.tryParse(row.text('last') ?? '');
    final opened = row.flag('opened');
    return switch (row.text('what')) {
      'organisation' => OrganisationRow(
          key: row.text('key') ?? '',
          name: row.text('name') ?? '',
          voen: row.text('voen'),
          category: CategoryNames.tryParse(row['category']),
          people: row.integer('people') ?? 0,
          openTenders: row.integer('open') ?? 0,
          tenders: tenders,
          lastTender: last,
          opened: opened,
        ),
      'person' => PersonRow(
          id: row.integer('id') ?? 0,
          organisationKey: row.text('key') ?? '',
          organisation: row.text('organisation') ?? '',
          name: row.text('name'),
          position: row.text('position'),
          category: CategoryNames.tryParse(row['category']),
          tenders: tenders,
          lastTender: last,
          opened: opened,
        ),
      'between' => BetweenRow(
          id: row.integer('id') ?? 0,
          count: row.integer('count') ?? 0,
          organisations: row.text('organisations') ?? '',
          position: row.text('position'),
          tenders: tenders,
          lastTender: last,
          opened: opened,
        ),
      _ => null,
    };
  }

  static ContactsView _view(String? name) {
    for (final MapEntry(:key, :value) in contactsViewNames.entries) {
      if (value == name) return key;
    }
    return ContactsView.organisations;
  }
}
