import 'package:equatable/equatable.dart';

class TenderContact extends Equatable {
  const TenderContact({
    required this.name,
    this.position,
    this.phone,
    this.phoneLabel,
    this.phoneExt,
    this.phoneNote,
    this.email,
    this.tenders = 0,
    this.lastTender,
  });

  final String name;
  final String? position;

  /// Zəng üçün nömrə.
  final String? phone;

  /// Eyni nömrənin oxunaqlı forması.
  final String? phoneLabel;

  /// Daxili nömrə.
  final String? phoneExt;

  /// Tam oxunmayan telefon, sifarişçinin yazdığı kimi: göstərilir, amma zəng edilmir.
  final String? phoneNote;
  final String? email;

  /// Onu göstərən tenderlərin sayı; 0 — məlum deyil.
  final int tenders;

  /// Sonuncu belə tenderin tarixi, serverin formatında.
  final String? lastTender;

  @override
  List<Object?> get props => [name, position, phone, phoneLabel, phoneExt, phoneNote, email, tenders, lastTender];
}

/// Sifarişçinin şəxsləri cavabda yoxdur, yalnız sayları var: adlar və telefonlar
/// düymə ilə ayrıca sorğuda gəlir, server isə açılan təşkilatları gün üzrə sayır.
class HiddenContacts extends Equatable {
  const HiddenContacts({required this.people, this.left, this.opened = false, this.refusal});

  final int people;

  /// Bu gün daha neçə təşkilat açmaq olar; `null` — limitsiz.
  final int? left;

  /// Təşkilat bu gün artıq açılıb: yenidən baxmaq limiti azaltmır.
  final bool opened;

  /// Doludursa, düymənin yerində bu göstərilir.
  final ContactsRefusal? refusal;

  @override
  List<Object?> get props => [people, left, opened, refusal];
}

/// Əlaqələrin niyə açılmadığı, serverin öz sözləri ilə.
class ContactsRefusal extends Equatable {
  const ContactsRefusal({required this.message, this.note, this.needsPlan = false});

  final String message;
  final String? note;

  /// Paket seçməklə açılır.
  final bool needsPlan;

  @override
  List<Object?> get props => [message, note, needsPlan];
}

/// "Əlaqələri aç" düyməsinin cavabı.
sealed class ContactsAnswer extends Equatable {
  const ContactsAnswer();
}

/// Cavab yalnız ekran açıq olduqca yaddaşda qalır, telefonda saxlanmır:
/// şəxs məlumatının silinməsini istəyə bilər.
final class ContactsOpened extends ContactsAnswer {
  const ContactsOpened(
    this.contacts, {
    this.organisations = const [],
    this.buyerKey,
    this.used,
  });

  final List<TenderContact> contacts;

  /// Vasitəçini göstərən təşkilatlar.
  final List<String> organisations;

  /// Təşkilatın "Sifarişçilər"də profili varsa.
  final String? buyerKey;

  /// Bu gün açılmış təşkilatların sayı.
  final int? used;

  @override
  List<Object?> get props => [contacts, organisations, buyerKey, used];
}

final class ContactsRefused extends ContactsAnswer {
  const ContactsRefused(this.refusal);

  final ContactsRefusal refusal;

  @override
  List<Object?> get props => [refusal];
}
