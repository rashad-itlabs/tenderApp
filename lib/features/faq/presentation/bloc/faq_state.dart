part of 'faq_bloc.dart';

final class FaqState extends Equatable {
  const FaqState({
    this.status = LoadStatus.initial,
    this.languageCode,
    this.items = const [],
    this.topic,
    this.query = '',
    this.expandedId,
    this.failure,
  });

  final LoadStatus status;
  final String? languageCode;
  final List<FaqItem> items;
  final FaqTopic? topic;
  final String query;
  final String? expandedId;
  final Failure? failure;

  List<FaqItem> get visible {
    final q = query.trim().toLowerCase();
    return items.where((i) {
      if (topic != null && i.topic != topic) return false;
      if (q.isEmpty) return true;
      return i.question.toLowerCase().contains(q) || i.answer.toLowerCase().contains(q);
    }).toList();
  }

  /// Nullable sahələr üçün funksiya ilə ötürülür ki, `null` təyin etmək mümkün olsun.
  FaqState copyWith({
    LoadStatus? status,
    String? languageCode,
    List<FaqItem>? items,
    FaqTopic? Function()? topic,
    String? query,
    String? Function()? expandedId,
    Failure? failure,
  }) {
    return FaqState(
      status: status ?? this.status,
      languageCode: languageCode ?? this.languageCode,
      items: items ?? this.items,
      topic: topic != null ? topic() : this.topic,
      query: query ?? this.query,
      expandedId: expandedId != null ? expandedId() : this.expandedId,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, languageCode, items, topic, query, expandedId, failure];
}
