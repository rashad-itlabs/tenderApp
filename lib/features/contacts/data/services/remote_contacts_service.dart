import '../../../../core/network/api_client.dart';
import '../../../tenders/data/services/contacts_opener.dart';
import '../../../tenders/domain/entities/tender_contacts.dart';
import '../../domain/entities/contacts_directory.dart';
import '../models/contacts_query.dart';
import '../models/directory_json.dart';
import 'contacts_service.dart';

class RemoteContactsService implements ContactsService {
  const RemoteContactsService(this._api);

  final ApiClient _api;

  @override
  Future<ContactsPage> fetchContacts(ContactsFilter filter, int page) async =>
      DirectoryJson.page(await _api.get('/api/mobile/contacts', query: ContactsQuery.list(filter, page)));

  @override
  Future<ContactsAnswer> open(ContactRow row) => openContacts(_api, ContactsQuery.open(row));
}
