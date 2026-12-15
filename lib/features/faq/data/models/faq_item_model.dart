import '../../domain/entities/faq_item.dart';

class FaqItemModel {
  const FaqItemModel({required this.id, required this.topic, required this.question, required this.answer});

  final String id;
  final String topic;
  final String question;
  final String answer;

  FaqItem toEntity() => FaqItem(id: id, topic: FaqTopic.fromKey(topic), question: question, answer: answer);
}
