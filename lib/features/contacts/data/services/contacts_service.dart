import '../../../tenders/domain/entities/tender_contacts.dart';
import '../../domain/entities/contacts_directory.dart';

/// "Əlaqələr"in API-si (docs/MOBILE-API.md, §6).
abstract interface class ContactsService {
  /// `GET /api/mobile/contacts`
  Future<ContactsPage> fetchContacts(ContactsFilter filter, int page);

  /// `POST /api/contacts/open` — server açılanı sayır, ona görə yalnız düymədən sonra çağırılır.
  Future<ContactsAnswer> open(ContactRow row);
}
