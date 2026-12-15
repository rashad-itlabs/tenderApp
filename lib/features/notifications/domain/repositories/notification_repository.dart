import '../../../../core/result/result.dart';
import '../entities/app_notification.dart';

abstract interface class NotificationRepository {
  Future<Result<List<AppNotification>>> getNotifications();

  Future<Result<void>> markRead(String id);

  Future<Result<void>> markAllRead();
}
