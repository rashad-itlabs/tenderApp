import '../../../core/network/api_client.dart';
import '../../../core/utils/json_x.dart';
import '../../../core/utils/server_time.dart';
import '../domain/entities/app_notification.dart';
import '../domain/entities/push_kind.dart';
import 'models/notification_model.dart';

/// Serverin bildiriş siyahısının bir səhifəsi.
typedef NotificationPage = ({List<NotificationModel> items, int pages, int unread});

/// Tətbiqin push bildirişləri (docs/MOBILE-API.md, §9). Sahib onları açmayıbsa,
/// hamısı `404` qaytarır: [FailureCode.notFound].
class PushApi {
  const PushApi(this._api);

  final ApiClient _api;

  /// Serverin id-si; lentin öz bildirişlərindən ayrılsın deyə.
  static const idPrefix = 'app:';

  /// `POST /api/mobile/devices`. Nəticə: bu hesabın paketi bildiriş alırmı.
  Future<bool> registerDevice(String token, String platform) async {
    final json = await _api.post('/api/mobile/devices', body: {'token': token, 'platform': platform});
    return json.flag('notifications');
  }

  /// `POST /api/mobile/devices/remove`: çıxışdan əvvəl, bu telefon daha heç nə almasın.
  Future<void> removeDevice(String token) => _api.post('/api/mobile/devices/remove', body: {'token': token});

  /// `GET /api/mobile/notifications?page=`: yenidən köhnəyə, səhifədə 30.
  Future<NotificationPage> fetchPage(int page) async {
    final json = await _api.get('/api/mobile/notifications', query: {'page': '$page'});
    return (
      items: [for (final item in json.objects('items')) ?_fromJson(item)],
      pages: json.integer('pages') ?? 1,
      unread: json.integer('unread') ?? 0,
    );
  }

  /// `POST /api/mobile/notifications/read`. [ids] serverin id-ləridir, [idPrefix]-siz.
  Future<void> markRead(List<String> ids) => _api.post('/api/mobile/notifications/read', body: {
        'ids': [for (final id in ids) int.tryParse(id) ?? id],
      });

  Future<void> markAllRead() => _api.post('/api/mobile/notifications/read', body: {'all': true});

  /// `GET /api/mobile/notifications/kinds`: göstəriləcək sırada.
  Future<List<PushKind>> fetchKinds() async => _kinds(await _api.get('/api/mobile/notifications/kinds'));

  /// `POST /api/mobile/notifications/kinds`. Nəticə: bütün növlər, yenidən.
  Future<List<PushKind>> setKind(String kind, {required bool on}) async =>
      _kinds(await _api.post('/api/mobile/notifications/kinds', body: {'kind': kind, 'on': on}));

  static List<PushKind> _kinds(Json json) => [
        for (final item in json.objects('kinds'))
          if (item.text('kind') case final kind?) PushKind(kind: kind, title: item.text('title') ?? kind, on: item.flag('on')),
      ];

  static NotificationModel? _fromJson(Json json) {
    final id = json.text('id');
    final type = switch (json.text('kind')) {
      'tender' => NotificationType.newTender,
      'deadline' => NotificationType.deadlineSoon,
      'change' => NotificationType.deadlineChanged,
      'plan_end' => NotificationType.planEnding,
      _ => null,
    };
    // Tətbiqin bu versiyasının tanımadığı növ göstərilmir.
    if (id == null || type == null) return null;
    return NotificationModel(
      id: '$idPrefix$id',
      type: type,
      // Siyahının vaxtları Bakı vaxtıdır.
      createdAt: ServerTime.baku(json['created_at']) ?? DateTime.now(),
      isRead: json.text('read_at') != null,
      tenderId: json.text('tender_id'),
      title: json.text('title'),
      body: json.text('body'),
    );
  }
}
