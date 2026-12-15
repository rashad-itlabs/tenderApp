import 'package:equatable/equatable.dart';

enum FaqTopic {
  notifications,
  payment,
  account,
  data;

  static FaqTopic fromKey(String key) => FaqTopic.values.firstWhere((e) => e.name == key, orElse: () => FaqTopic.data);
}

class FaqItem extends Equatable {
  const FaqItem({required this.id, required this.topic, required this.question, required this.answer});

  final String id;
  final FaqTopic topic;
  final String question;

  /// `**qalın**` işarələməsini dəstəkləyir.
  final String answer;

  @override
  List<Object?> get props => [id, topic, question, answer];
}
