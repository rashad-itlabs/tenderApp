import 'package:equatable/equatable.dart';

import '../../../intel/domain/entities/intel.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../../tenders/domain/entities/tender_contacts.dart';

/// "Əlaqələr"in bölmələri.
enum ContactsView {
  organisations,
  people,

  /// Üç və daha çox təşkilatın göstərdiyi şəxslər.
  between,

  /// Bu gün açılanlar.
  opened,
}

enum ContactsActivity {
  /// İndi açıq tenderi var.
  open,
  quarter,
  year,
}

enum ContactsSort { mostActive, openTenders, recent, name }

class ContactsFilter extends Equatable implements IntelFilter<ContactsFilter> {
  const ContactsFilter({
    this.view = ContactsView.organisations,
    this.query = '',
    this.category,
    this.mine = false,
    this.activity,
    this.sort = ContactsSort.mostActive,
    this.onlyNew = false,
  });

  final ContactsView view;

  /// Təşkilatın adı və ya VÖEN: şəxsin adı ilə axtarış yoxdur.
  @override
  final String query;
  final CategoryCode? category;

  /// Profildə seçilmiş kateqoriyalar; [category] ilə birlikdə işləmir.
  final bool mine;
  final ContactsActivity? activity;
  final ContactsSort sort;

  /// Son 90 gündə yeni şəxslər, yalnız [ContactsView.people]-də.
  final bool onlyNew;

  /// Filtr pəncərəsində seçilmiş şərtlərin sayı.
  int get activeCount => [
        category != null || mine,
        activity != null,
        sort != ContactsSort.mostActive,
      ].where((active) => active).length;

  ContactsFilter withView(ContactsView view) => copyWith(view: view, onlyNew: false);

  @override
  ContactsFilter withQuery(String query) => copyWith(query: query);

  /// Boşaldıla bilən sahələr funksiya ilə verilir: `activity: () => null`.
  ContactsFilter copyWith({
    ContactsView? view,
    String? query,
    CategoryCode? Function()? category,
    bool? mine,
    ContactsActivity? Function()? activity,
    ContactsSort? sort,
    bool? onlyNew,
  }) =>
      ContactsFilter(
        view: view ?? this.view,
        query: query ?? this.query,
        category: category == null ? this.category : category(),
        mine: mine ?? this.mine,
        activity: activity == null ? this.activity : activity(),
        sort: sort ?? this.sort,
        onlyNew: onlyNew ?? this.onlyNew,
      );

  @override
  List<Object?> get props => [view, query, category, mine, activity, sort, onlyNew];
}

/// Siyahının sətri. Şəxsin adı, telefonu və e-poçtu burada yoxdur: onlar düymədən sonra gəlir.
sealed class ContactRow extends Equatable {
  const ContactRow({required this.tenders, this.lastTender, this.opened = false});

  final int tenders;
  final DateTime? lastTender;

  /// Siyahı gələndə artıq bu gün açılmışdı.
  final bool opened;

  /// Günlük limitdə nəyin sayıldığı: şəxs bütün təşkilatını açır.
  String get openKey;
}

final class OrganisationRow extends ContactRow {
  const OrganisationRow({
    required this.key,
    required this.name,
    required this.people,
    required super.tenders,
    super.lastTender,
    super.opened,
    this.voen,
    this.category,
    this.openTenders = 0,
  });

  final String key;
  final String name;
  final int people;
  final String? voen;
  final CategoryCode? category;
  final int openTenders;

  @override
  String get openKey => key;

  @override
  List<Object?> get props => [key, name, people, tenders, lastTender, opened, voen, category, openTenders];
}

final class PersonRow extends ContactRow {
  const PersonRow({
    required this.id,
    required this.organisationKey,
    required this.organisation,
    required super.tenders,
    super.lastTender,
    super.opened,
    this.name,
    this.position,
    this.category,
  });

  final int id;
  final String organisationKey;
  final String organisation;

  /// Yalnız təşkilat bu gün açılıbsa.
  final String? name;
  final String? position;
  final CategoryCode? category;

  @override
  String get openKey => organisationKey;

  @override
  List<Object?> get props =>
      [id, organisationKey, organisation, tenders, lastTender, opened, name, position, category];
}

final class BetweenRow extends ContactRow {
  const BetweenRow({
    required this.id,
    required this.count,
    required this.organisations,
    required super.tenders,
    super.lastTender,
    super.opened,
    this.position,
  });

  final int id;

  /// Neçə təşkilat onu göstərib.
  final int count;

  /// İlk təşkilatların adları, serverin mətni ilə.
  final String organisations;
  final String? position;

  @override
  String get openKey => '#$id';

  @override
  List<Object?> get props => [id, count, organisations, tenders, lastTender, opened, position];
}

/// Bütün kataloqun rəqəmləri, filtrdən asılı deyil.
typedef ContactsFacts = ({int withOpenTender, int people, int newPeople, int between});

class ContactsPage extends IntelPage<ContactRow> {
  const ContactsPage({
    required super.items,
    required super.total,
    required super.page,
    required super.pages,
    required super.access,
    super.ready,
    required this.view,
    required this.facts,
    this.used = 0,
    this.limit,
    this.refusal,
  });

  final ContactsView view;
  final ContactsFacts facts;

  /// Bu gün açılmış təşkilatların sayı.
  final int used;

  /// Gündə neçə təşkilat açmaq olar; `null` — limitsiz.
  final int? limit;

  /// Niyə açılmır: paket yoxdur və ya limit bitib.
  final ContactsRefusal? refusal;

  @override
  List<Object?> get props => [...super.props, view, facts, used, limit, refusal];
}
