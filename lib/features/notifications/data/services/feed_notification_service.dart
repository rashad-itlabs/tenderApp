import '../../../../core/errors/failure.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../account/data/account_api.dart';
import '../../../account/data/account_model.dart';
import '../../../tenders/data/models/tender_model.dart';
import '../../../tenders/data/services/tender_service.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/push_kind.dart';
import '../models/notification_model.dart';
import 'notification_service.dart';

/// Lent kabinetin real məlumatından qurulur (uyğun yeni tenderlər, müddəti sabah
/// bitən seçilmişlər, paket, hesabın təsdiqi). Serverin siyahısı açıqdırsa, onunla
/// birləşir (`AppNotificationService`). Oxunmuş bildirişlər bu cihazda saxlanılır.
class FeedNotificationService implements NotificationService {
  FeedNotificationService(this._tenders, this._account, this._storage);

  static const _recentTenders = 50;
  static const _tenderAge = Duration(days: 7);

  /// İlk açılışda yalnız son sutkanın bildirişləri oxunmamış sayılır.
  static const _freshAge = Duration(days: 1);

  final TenderService _tenders;
  final AccountApi _account;
  final LocalStorage _storage;

  String? _userId;
  List<NotificationModel> _items = const [];

  @override
  Future<List<NotificationModel>> fetchNotifications() async {
    final now = DateTime.now();
    final account = await _account.fetch();
    final matching = await _orEmpty(_tenders.fetchMatching(limit: _recentTenders));
    final saved = await _orEmpty(_tenders.fetchSavedTenders());

    final items = [
      ..._newTenders(matching, now),
      ?_deadlines(saved, now),
      ?_subscription(account),
      ?_approval(account),
    ];

    final userId = _userId = account.user.id;
    final stored = _storage.getStringList(_key(userId))?.toSet();
    final read = stored ?? {for (final n in items) if (now.difference(n.createdAt) > _freshAge) n.id};
    _items = [for (final n in items) n.copyWith(isRead: read.contains(n.id))];
    // Siyahıdan çıxmış bildirişlərin id-ləri yığılıb qalmasın.
    await _saveRead();
    return _items;
  }

  /// Paketi olmayan istifadəçiyə tender bildirişləri göstərilmir.
  static Future<List<TenderModel>> _orEmpty(Future<List<TenderModel>> request) async {
    try {
      return await request;
    } on AppException catch (e) {
      if (e.code == FailureCode.subscriptionRequired) return const [];
      rethrow;
    }
  }

  static Iterable<NotificationModel> _newTenders(List<TenderModel> tenders, DateTime now) sync* {
    for (final t in tenders) {
      final publishedAt = t.publishedAt;
      if (publishedAt == null || now.difference(publishedAt) > _tenderAge) continue;
      yield NotificationModel(
        id: 'tender:${t.id}',
        type: NotificationType.newTender,
        createdAt: publishedAt,
        tenderId: t.id,
        tenderTitle: t.title,
        category: t.category,
        organization: t.organization,
      );
    }
  }

  static NotificationModel? _deadlines(List<TenderModel> saved, DateTime now) {
    final dates = [
      for (final t in saved.where((t) => t.reminderOn && !t.isClosed))
        if (t.toEntity().calendarDaysLeft(now) == 1) t.deadline!,
    ]..sort();
    if (dates.isEmpty) return null;
    final today = DateTime(now.year, now.month, now.day);
    return NotificationModel(
      id: 'deadline:${today.toIso8601String().substring(0, 10)}:${dates.length}',
      type: NotificationType.deadlineSoon,
      createdAt: today,
      count: dates.length,
      date: dates.first,
    );
  }

  static NotificationModel? _subscription(AccountModel account) {
    final subscription = account.subscription;
    if (subscription == null) return null;
    return NotificationModel(
      id: 'subscription:${subscription.startedAt.toUtc().toIso8601String()}',
      type: NotificationType.subscription,
      createdAt: subscription.startedAt,
      planName: subscription.plan.code.name,
      date: subscription.expiresAt,
    );
  }

  static NotificationModel? _approval(AccountModel account) {
    final approvedAt = account.approvedAt;
    if (approvedAt == null) return null;
    return NotificationModel(id: 'approved', type: NotificationType.profile, createdAt: approvedAt);
  }

  static String _key(String userId) => '${StorageKeys.readNotifications}$userId';

  Future<void> _saveRead() async {
    final userId = _userId;
    if (userId == null) return;
    await _storage.setStringList(_key(userId), [
      for (final n in _items)
        if (n.isRead) n.id,
    ]);
  }

  @override
  Future<void> markRead(String id) {
    _items = [for (final n in _items) n.id == id ? n.copyWith(isRead: true) : n];
    return _saveRead();
  }

  @override
  Future<void> markAllRead() {
    _items = [for (final n in _items) n.copyWith(isRead: true)];
    return _saveRead();
  }

  /// Push növləri yalnız serverdədir.
  @override
  Future<List<PushKind>> fetchKinds() => throw const AppException(FailureCode.notFound);

  @override
  Future<List<PushKind>> setKind(String kind, {required bool on}) => throw const AppException(FailureCode.notFound);
}
