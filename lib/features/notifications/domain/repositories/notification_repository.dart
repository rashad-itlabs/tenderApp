import '../../../../core/result/result.dart';
import '../entities/app_notification.dart';
import '../entities/push_kind.dart';

abstract interface class NotificationRepository {
  Future<Result<List<AppNotification>>> getNotifications();

  Future<Result<void>> markRead(String id);

  Future<Result<void>> markAllRead();

  Future<Result<List<PushKind>>> getKinds();

  Future<Result<List<PushKind>>> setKind(String kind, {required bool on});
}
