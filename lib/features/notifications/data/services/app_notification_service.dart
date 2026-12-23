import '../../../../core/errors/failure.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/push_kind.dart';
import '../models/notification_model.dart';
import '../push_api.dart';
import 'notification_service.dart';

/// Serverin bildirişləri (push-ları getdi-getmədi, hamısı siyahıdadır) və lent.
/// Server siyahını hələ açmayıbsa (`404`), yalnız lent göstərilir.
///
/// Lentin bildirişi serverdə də varsa, iki dəfə göstərilmir: eyni tenderin
/// "yeni tender"i və serverin bu günkü son tarix bildirişi olanda lentinki.
class AppNotificationService implements NotificationService {
  AppNotificationService(this._push, this._feed);

  /// Siyahının yalnız ilk səhifəsi: yenidən köhnəyə 30 bildiriş.
  static const _firstPage = 1;

  final PushApi _push;

  /// Kabinetdən qurulan lent (`FeedNotificationService`).
  final NotificationService _feed;

  /// Son yükləmədə serverin siyahısı açıq idi.
  bool _server = false;

  @override
  Future<List<NotificationModel>> fetchNotifications() async {
    final server = await _serverItems();
    final feed = await _feed.fetchNotifications();
    if (server == null) return feed;

    final now = DateTime.now();
    final tenders = {
      for (final n in server)
        if (n.type == NotificationType.newTender && n.tenderId != null) n.tenderId,
    };
    final deadlineToday = server.any((n) => n.type == NotificationType.deadlineSoon && _sameDay(n.createdAt, now));
    return [
      ...server,
      for (final n in feed)
        if (!(n.type == NotificationType.newTender && tenders.contains(n.tenderId)) &&
            !(n.type == NotificationType.deadlineSoon && deadlineToday))
          n,
    ];
  }

  Future<List<NotificationModel>?> _serverItems() async {
    try {
      final page = await _push.fetchPage(_firstPage);
      _server = true;
      return page.items;
    } on AppException catch (e) {
      if (e.code != FailureCode.notFound) rethrow;
      _server = false;
      return null;
    }
  }

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Future<void> markRead(String id) => id.startsWith(PushApi.idPrefix)
      ? _push.markRead([id.substring(PushApi.idPrefix.length)])
      : _feed.markRead(id);

  @override
  Future<void> markAllRead() async {
    if (_server) await _push.markAllRead();
    await _feed.markAllRead();
  }

  @override
  Future<List<PushKind>> fetchKinds() => _push.fetchKinds();

  @override
  Future<List<PushKind>> setKind(String kind, {required bool on}) => _push.setKind(kind, on: on);
}
