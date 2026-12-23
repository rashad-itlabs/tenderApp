import 'package:equatable/equatable.dart';

/// Push bildirişinin növü və müştərinin onu açıb-bağlaması.
/// [title] serverdəndir, müştərinin dilində.
class PushKind extends Equatable {
  const PushKind({required this.kind, required this.title, required this.on});

  final String kind;
  final String title;
  final bool on;

  PushKind copyWith({bool? on}) => PushKind(kind: kind, title: title, on: on ?? this.on);

  @override
  List<Object?> get props => [kind, title, on];
}
