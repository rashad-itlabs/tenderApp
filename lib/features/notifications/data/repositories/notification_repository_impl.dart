import '../../../../core/result/result.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/push_kind.dart';
import '../../domain/repositories/notification_repository.dart';
import '../services/notification_service.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this._service);

  final NotificationService _service;

  @override
  Future<Result<List<AppNotification>>> getNotifications() => guard(() async {
        final list = (await _service.fetchNotifications()).map((m) => m.toEntity()).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
      });

  @override
  Future<Result<void>> markRead(String id) => guard(() => _service.markRead(id));

  @override
  Future<Result<void>> markAllRead() => guard(_service.markAllRead);

  @override
  Future<Result<List<PushKind>>> getKinds() => guard(_service.fetchKinds);

  @override
  Future<Result<List<PushKind>>> setKind(String kind, {required bool on}) => guard(() => _service.setKind(kind, on: on));
}
