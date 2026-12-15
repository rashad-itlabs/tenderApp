import '../../../../core/result/result.dart';
import '../entities/faq_item.dart';

abstract interface class FaqRepository {
  /// Məzmun serverdən seçilmiş dildə gəlir.
  Future<Result<List<FaqItem>>> getFaq(String languageCode);
}
