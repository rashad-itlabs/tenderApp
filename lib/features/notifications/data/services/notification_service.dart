import '../models/notification_model.dart';

abstract interface class NotificationService {
  /// `GET /me/notifications`
  Future<List<NotificationModel>> fetchNotifications();

  /// `POST /me/notifications/{id}/read`
  Future<void> markRead(String id);

  /// `POST /me/notifications/read-all`
  Future<void> markAllRead();
}
