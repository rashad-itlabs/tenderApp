import '../../domain/entities/push_kind.dart';
import '../models/notification_model.dart';

abstract interface class NotificationService {
  Future<List<NotificationModel>> fetchNotifications();

  Future<void> markRead(String id);

  Future<void> markAllRead();

  /// Push bildirişlərinin növləri və müştərinin seçimi.
  Future<List<PushKind>> fetchKinds();

  /// Nəticə: bütün növlər, yenidən.
  Future<List<PushKind>> setKind(String kind, {required bool on});
}
