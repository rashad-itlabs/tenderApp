part of 'tender_detail_bloc.dart';

sealed class TenderDetailEvent extends Equatable {
  const TenderDetailEvent();

  @override
  List<Object?> get props => [];
}

final class TenderDetailStarted extends TenderDetailEvent {
  const TenderDetailStarted();
}

/// Tender seçilmişlərə əlavə olundu və ya silindi: serverdə xatırlatma da
/// onunla birlikdə açılır və ya silinir.
final class TenderDetailSavedChanged extends TenderDetailEvent {
  const TenderDetailSavedChanged({required this.saved});

  final bool saved;

  @override
  List<Object?> get props => [saved];
}

/// "Sənəd hazırlığında kömək" müraciəti.
final class TenderDetailHelpRequested extends TenderDetailEvent {
  const TenderDetailHelpRequested(this.request);

  final HelpRequest request;

  @override
  List<Object?> get props => [request];
}

/// "Əlaqələri aç" düyməsi.
final class TenderDetailContactsRequested extends TenderDetailEvent {
  const TenderDetailContactsRequested();
}

/// Bu tender üzrə xatırlatmaları açıb-bağlayır.
final class TenderDetailFollowToggled extends TenderDetailEvent {
  const TenderDetailFollowToggled();
}
