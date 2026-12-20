import '../../../../core/result/result.dart';
import '../../../tenders/domain/entities/tender_contacts.dart';
import '../entities/contacts_directory.dart';

/// Dövlət təşkilatlarında satınalmaya cavabdeh şəxslər.
abstract interface class ContactsRepository {
  Future<Result<ContactsPage>> getContacts(ContactsFilter filter, int page);

  /// Sətrin şəxslərini açır; açılan təşkilat günlük limitdən sayılır.
  Future<Result<ContactsAnswer>> open(ContactRow row);
}
