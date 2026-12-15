part of 'notifications_bloc.dart';

sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

/// İlk yükləmə və ya yeniləmə.
final class NotificationsStarted extends NotificationsEvent {
  const NotificationsStarted({this.completer});

  final Completer<void>? completer;
}

final class NotificationsTabChanged extends NotificationsEvent {
  const NotificationsTabChanged(this.tab);

  final NotificationTab tab;

  @override
  List<Object?> get props => [tab];
}

/// Bildirişə toxunuldu — oxunmuş sayılır.
final class NotificationOpened extends NotificationsEvent {
  const NotificationOpened(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class NotificationsAllRead extends NotificationsEvent {
  const NotificationsAllRead();
}

/// Hesabdan çıxanda.
final class NotificationsCleared extends NotificationsEvent {
  const NotificationsCleared();
}
