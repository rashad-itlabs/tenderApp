import '../models/faq_item_model.dart';

abstract interface class FaqService {
  /// `GET /faq?lang=az`
  Future<List<FaqItemModel>> fetchFaq(String languageCode);
}
