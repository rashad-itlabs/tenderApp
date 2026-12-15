import 'package:flutter_test/flutter_test.dart';
import 'package:tender/features/notifications/domain/entities/app_notification.dart';
import 'package:tender/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:tender/features/tenders/domain/entities/tender_category.dart';
import 'package:tender/features/tenders/domain/entities/tender_filter.dart';

void main() {
  test('TenderFilter.activeCount və clearSheet', () {
    const f = TenderFilter(
      query: 'təmir',
      categories: {CategoryCode.it},
      status: DeadlineStatus.activeOnly,
      budgetMin: 10000,
      sort: TenderSort.endingSoon,
    );
    expect(f.activeCount, 3);
    final cleared = f.clearSheet();
    expect(cleared.activeCount, 0);
    expect(cleared.query, 'təmir');
    expect(cleared.sort, TenderSort.endingSoon);
  });

  test('NotificationsState tabları və oxunmamışlar', () {
    final now = DateTime.now();
    final state = NotificationsState(
      items: [
        AppNotification(id: '1', type: NotificationType.newTender, createdAt: now),
        AppNotification(id: '2', type: NotificationType.subscription, createdAt: now, isRead: true),
        AppNotification(id: '3', type: NotificationType.deadlineSoon, createdAt: now),
      ],
    );
    expect(state.unreadCount, 2);
    expect(state.copyWith(tab: NotificationTab.tenders).visible.map((n) => n.id), ['1', '3']);
    expect(state.copyWith(tab: NotificationTab.system).visible.map((n) => n.id), ['2']);
  });
}
