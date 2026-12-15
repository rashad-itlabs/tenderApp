part of 'tender_detail_bloc.dart';

sealed class TenderDetailEvent extends Equatable {
  const TenderDetailEvent();

  @override
  List<Object?> get props => [];
}

final class TenderDetailStarted extends TenderDetailEvent {
  const TenderDetailStarted();
}

/// Bu tender üzrə xatırlatmaları açıb-bağlayır.
final class TenderDetailFollowToggled extends TenderDetailEvent {
  const TenderDetailFollowToggled();
}
