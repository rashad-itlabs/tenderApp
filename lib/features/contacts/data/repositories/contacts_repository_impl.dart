import '../../../../core/result/result.dart';
import '../../../tenders/domain/entities/tender_contacts.dart';
import '../../domain/entities/contacts_directory.dart';
import '../../domain/repositories/contacts_repository.dart';
import '../services/contacts_service.dart';

class ContactsRepositoryImpl implements ContactsRepository {
  const ContactsRepositoryImpl(this._service);

  final ContactsService _service;

  @override
  Future<Result<ContactsPage>> getContacts(ContactsFilter filter, int page) =>
      guard(() => _service.fetchContacts(filter, page));

  @override
  Future<Result<ContactsAnswer>> open(ContactRow row) => guard(() => _service.open(row));
}
