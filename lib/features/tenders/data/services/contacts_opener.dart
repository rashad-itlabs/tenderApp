import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/tender_contacts.dart';
import '../models/contacts_json.dart';

/// `POST /api/contacts/open`: tenderin, təşkilatın, şəxsin və ya vasitəçinin əlaqələri.
/// Server açılan təşkilatı günlük limitdən sayır.
Future<ContactsAnswer> openContacts(ApiClient api, Json body) async {
  try {
    return ContactsJson.opened(await api.post('/api/contacts/open', body: body));
  } on AppException catch (e) {
    // Paketsiz hesab və bitmiş limit (403), göstəriləsi şəxs olmayanda (404): səbəb serverin sözləri ilə göstərilir.
    final refusal = switch (e.code) {
      FailureCode.subscriptionRequired || FailureCode.notFound => ContactsJson.refusal(e.data),
      _ => null,
    };
    if (refusal == null) rethrow;
    return ContactsRefused(refusal);
  }
}
