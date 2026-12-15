import '../../../../core/result/result.dart';
import '../../domain/entities/faq_item.dart';
import '../../domain/repositories/faq_repository.dart';
import '../services/faq_service.dart';

class FaqRepositoryImpl implements FaqRepository {
  const FaqRepositoryImpl(this._service);

  final FaqService _service;

  @override
  Future<Result<List<FaqItem>>> getFaq(String languageCode) =>
      guard(() async => (await _service.fetchFaq(languageCode)).map((m) => m.toEntity()).toList());
}
