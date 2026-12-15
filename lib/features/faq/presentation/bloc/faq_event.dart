part of 'faq_bloc.dart';

sealed class FaqEvent extends Equatable {
  const FaqEvent();

  @override
  List<Object?> get props => [];
}

/// Məzmun seçilmiş dildə yüklənir; dil dəyişəndə yenidən çağırılır.
final class FaqStarted extends FaqEvent {
  const FaqStarted(this.languageCode);

  final String languageCode;

  @override
  List<Object?> get props => [languageCode];
}

final class FaqQueryChanged extends FaqEvent {
  const FaqQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// `null` — bütün mövzular.
final class FaqTopicChanged extends FaqEvent {
  const FaqTopicChanged(this.topic);

  final FaqTopic? topic;

  @override
  List<Object?> get props => [topic];
}

final class FaqItemToggled extends FaqEvent {
  const FaqItemToggled(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}
