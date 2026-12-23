import '../../../../core/constants/app_constants.dart';
import '../../../tenders/data/services/mock/tender_mock_data.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/push_kind.dart';
import '../models/notification_model.dart';
import 'notification_service.dart';

class MockNotificationService implements NotificationService {
  MockNotificationService();

  late final List<NotificationModel> _items = _seed();

  var _kinds = const [
    PushKind(kind: 'tender', title: 'Yeni uyğun tenderlər', on: true),
    PushKind(kind: 'deadline', title: 'Saxlanılan tenderlərin son tarixi', on: true),
    PushKind(kind: 'change', title: 'Son tarixin dəyişməsi', on: true),
    PushKind(kind: 'plan_end', title: 'Paketin bitməsi', on: true),
  ];

  static List<NotificationModel> _seed() {
    final now = DateTime.now();
    final recent = TenderMockData.all.reversed.take(6).toList();
    NotificationModel tender(int i, Duration ago, {bool read = false, bool whatsapp = false}) {
      final t = recent[i % recent.length];
      return NotificationModel(
        id: 'n_t$i',
        type: NotificationType.newTender,
        createdAt: now.subtract(ago),
        isRead: read,
        channels: {NotificationChannel.email, if (whatsapp) NotificationChannel.whatsapp},
        tenderId: t.id,
        tenderTitle: t.title,
        category: t.category,
        organization: t.organization,
      );
    }

    final yesterday = DateTime(now.year, now.month, now.day).subtract(const Duration(hours: 7, minutes: 20));
    return [
      tender(0, const Duration(minutes: 5), whatsapp: true),
      tender(1, const Duration(minutes: 32)),
      NotificationModel(
        id: 'n_u1',
        type: NotificationType.deadlineSoon,
        createdAt: now.subtract(const Duration(hours: 1)),
        isRead: false,
        count: 2,
        date: DateTime(now.year, now.month, now.day + 1, 17),
      ),
      NotificationModel(
        id: 'n_y1',
        type: NotificationType.newTender,
        createdAt: yesterday,
        isRead: true,
        channels: const {NotificationChannel.email},
        tenderId: recent[2].id,
        tenderTitle: recent[2].title,
        category: recent[2].category,
        organization: recent[2].organization,
      ),
      NotificationModel(
        id: 'n_s1',
        type: NotificationType.subscription,
        createdAt: yesterday.subtract(const Duration(hours: 6, minutes: 35)),
        isRead: true,
        planName: 'pro',
        date: now.add(const Duration(days: 18)),
      ),
      NotificationModel(
        id: 'n_p1',
        type: NotificationType.profile,
        createdAt: now.subtract(const Duration(days: 3, hours: 2)),
        isRead: true,
      ),
      tender(3, const Duration(days: 4, hours: 5), read: true),
      tender(4, const Duration(days: 5, hours: 1), read: true),
    ];
  }

  @override
  Future<List<NotificationModel>> fetchNotifications() async {
    await Future<void>.delayed(AppConstants.mockLatency);
    return List.unmodifiable(_items);
  }

  @override
  Future<void> markRead(String id) async {
    await Future<void>.delayed(AppConstants.mockLatency * .2);
    final i = _items.indexWhere((n) => n.id == id);
    if (i >= 0) _items[i] = _items[i].copyWith(isRead: true);
  }

  @override
  Future<void> markAllRead() async {
    await Future<void>.delayed(AppConstants.mockLatency * .4);
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
  }

  @override
  Future<List<PushKind>> fetchKinds() async {
    await Future<void>.delayed(AppConstants.mockLatency * .4);
    return _kinds;
  }

  @override
  Future<List<PushKind>> setKind(String kind, {required bool on}) async {
    await Future<void>.delayed(AppConstants.mockLatency * .2);
    return _kinds = [for (final k in _kinds) k.kind == kind ? k.copyWith(on: on) : k];
  }
}
