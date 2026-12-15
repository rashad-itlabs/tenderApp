part of 'notifications_bloc.dart';

enum NotificationTab { all, tenders, system }

final class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = LoadStatus.initial,
    this.items = const [],
    this.tab = NotificationTab.all,
    this.failure,
  });

  final LoadStatus status;

  /// Yenidən köhnəyə doğru.
  final List<AppNotification> items;
  final NotificationTab tab;
  final Failure? failure;

  int get unreadCount => items.where((n) => !n.isRead).length;

  List<AppNotification> get visible => switch (tab) {
        NotificationTab.all => items,
        NotificationTab.tenders => items.where((n) => n.type.isTenderRelated).toList(),
        NotificationTab.system => items.where((n) => !n.type.isTenderRelated).toList(),
      };

  NotificationsState copyWith({
    LoadStatus? status,
    List<AppNotification>? items,
    NotificationTab? tab,
    Failure? failure,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      tab: tab ?? this.tab,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, items, tab, failure];
}
