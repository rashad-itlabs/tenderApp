import '../../../../core/utils/json_x.dart';
import '../../domain/entities/tender_contacts.dart';

/// Tenderin əlaqədar şəxsləri (docs/MOBILE-API.md, «Əlaqələr»).
abstract final class ContactsJson {
  /// `tender.contacts`: şəxslərin sayı və bu hesabın onları aça bilib-bilməməsi.
  static HiddenContacts? hidden(Json? json) {
    final people = json?.integer('people') ?? 0;
    if (json == null || people <= 0) return null;
    return HiddenContacts(
      people: people,
      left: json.integer('left'),
      opened: json.flag('opened'),
      refusal: refusal(json.object('refusal')),
    );
  }

  /// İmtina kartı həm `tender.contacts`-da, həm də `POST /api/contacts/open` xətasında eynidir.
  /// `state` yoxdursa, cavab bu bölmənin deyil.
  static ContactsRefusal? refusal(Json? json) {
    final message = json?.text('message');
    if (json == null || message == null || json.text('state') == null) return null;
    return ContactsRefusal(message: message, note: json.text('note'), needsPlan: json.text('link') != null);
  }

  /// `POST /api/contacts/open`
  static ContactsOpened opened(Json json) => ContactsOpened(
        json.objects('people').map(_person).toList(growable: false),
        organisations: [for (final name in json['organisations'] as List<dynamic>? ?? const []) '$name'],
        // `url` yalnız profili olan təşkilatda doludur.
        buyerKey: json.text('url') == null ? null : json.text('key'),
        used: json.integer('used'),
      );

  /// Hər sahə boş ola bilər.
  static TenderContact _person(Json json) {
    final phone = json.text('phone');
    final label = json.text('phone_label');
    final note = json.text('phone_text');
    final email = json.text('email');
    return TenderContact(
      name: json.text('name') ?? label ?? phone ?? note ?? email ?? '—',
      position: json.text('position'),
      phone: phone,
      phoneLabel: label,
      phoneExt: json.text('phone_ext'),
      phoneNote: note,
      email: email,
      tenders: json.integer('tenders') ?? 0,
      lastTender: json.text('last'),
    );
  }
}
