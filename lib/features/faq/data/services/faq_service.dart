import '../models/faq_item_model.dart';

abstract interface class FaqService {
  Future<List<FaqItemModel>> fetchFaq(String languageCode);
}
