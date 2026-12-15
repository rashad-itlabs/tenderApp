import '../../domain/entities/faq_item.dart';

class FaqItemModel {
  const FaqItemModel({required this.id, required this.topic, required this.question, required this.answer});

  factory FaqItemModel.fromJson(Map<String, dynamic> json) => FaqItemModel(
        id: json['id'] as String,
        topic: json['topic'] as String,
        question: json['question'] as String,
        answer: json['answer'] as String,
      );

  final String id;
  final String topic;
  final String question;
  final String answer;

  FaqItem toEntity() => FaqItem(id: id, topic: FaqTopic.fromKey(topic), question: question, answer: answer);
}
