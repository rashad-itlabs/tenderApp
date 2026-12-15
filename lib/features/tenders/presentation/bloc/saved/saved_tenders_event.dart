part of 'saved_tenders_bloc.dart';

sealed class SavedTendersEvent extends Equatable {
  const SavedTendersEvent();

  @override
  List<Object?> get props => [];
}

/// İlk yükləmə və yeniləmə.
final class SavedTendersStarted extends SavedTendersEvent {
  const SavedTendersStarted({this.completer});

  final Completer<void>? completer;
}

final class SavedTenderToggled extends SavedTendersEvent {
  const SavedTenderToggled(this.tender);

  final Tender tender;

  @override
  List<Object?> get props => [tender];
}

/// Hesabdan çıxanda.
final class SavedTendersCleared extends SavedTendersEvent {
  const SavedTendersCleared();
}
