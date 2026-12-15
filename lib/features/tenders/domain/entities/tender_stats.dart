import 'package:equatable/equatable.dart';

class TenderStats extends Equatable {
  const TenderStats({
    required this.active,
    required this.newToday,
    required this.urgent,
    required this.lastSyncedAt,
  });

  final int active;
  final int newToday;
  final int urgent;
  final DateTime lastSyncedAt;

  @override
  List<Object?> get props => [active, newToday, urgent, lastSyncedAt];
}
