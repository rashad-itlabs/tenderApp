import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notification_repository.dart';

part 'notifications_event.dart';
part 'notifications_state.dart';

/// Tətbiq səviyyəsində: alt menyudakı nişan oxunmamışların sayını göstərir.
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc(this._repository, {Stream<void>? accessChanges}) : super(const NotificationsState()) {
    on<NotificationsStarted>(_onLoad, transformer: restartable());
    on<NotificationsTabChanged>((e, emit) => emit(state.copyWith(tab: e.tab)));
    on<NotificationOpened>(_onOpened);
    on<NotificationPushOpened>(_onPushOpened, transformer: sequential());
    on<NotificationsAllRead>(_onAllRead, transformer: droppable());
    on<NotificationsCleared>((e, emit) => emit(const NotificationsState()));
    _accessChanges = accessChanges?.listen((_) => add(const NotificationsStarted()));
  }

  final NotificationRepository _repository;
  late final StreamSubscription<void>? _accessChanges;

  Future<void> _onLoad(NotificationsStarted event, Emitter<NotificationsState> emit) async {
    if (state.items.isEmpty) emit(state.copyWith(status: LoadStatus.loading));
    final result = await _repository.getNotifications();
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: LoadStatus.success, items: value));
      case Err(:final failure):
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
    event.completer?.complete();
  }

  Future<void> _onOpened(NotificationOpened event, Emitter<NotificationsState> emit) async {
    final item = state.items.where((n) => n.id == event.id).firstOrNull;
    if (item == null || item.isRead) return;
    emit(state.copyWith(items: [for (final n in state.items) n.id == event.id ? n.copyWith(isRead: true) : n]));
    await _repository.markRead(event.id);
  }

  Future<void> _onPushOpened(NotificationPushOpened event, Emitter<NotificationsState> emit) async {
    if (event.id case final id?) await _repository.markRead(id);
    add(const NotificationsStarted());
  }

  Future<void> _onAllRead(NotificationsAllRead event, Emitter<NotificationsState> emit) async {
    if (state.unreadCount == 0) return;
    final before = state.items;
    emit(state.copyWith(items: [for (final n in state.items) n.copyWith(isRead: true)]));
    final result = await _repository.markAllRead();
    if (!result.isOk) emit(state.copyWith(items: before));
  }

  @override
  Future<void> close() async {
    await _accessChanges?.cancel();
    return super.close();
  }
}
