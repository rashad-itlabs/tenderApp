part of 'tender_list_bloc.dart';

final class TenderListState extends Equatable {
  const TenderListState({
    this.filter = const TenderFilter(),
    this.status = LoadStatus.initial,
    this.tenders = const [],
    this.total = 0,
    this.page = 1,
    this.hasMore = false,
    this.loadingMore = false,
    this.lastSyncedAt,
    this.failure,
    this.uiRequest,
  });

  final TenderFilter filter;
  final LoadStatus status;
  final List<Tender> tenders;
  final int total;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  /// etender.gov.az ilə son sinxronizasiya.
  final DateTime? lastSyncedAt;
  final Failure? failure;

  /// Səhifə bunu dinləyib axtarış sahəsini fokuslayır və ya filtrləri açır.
  final Notice<TenderListUiRequest>? uiRequest;

  TenderListState copyWith({
    TenderFilter? filter,
    LoadStatus? status,
    List<Tender>? tenders,
    int? total,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    DateTime? lastSyncedAt,
    Failure? failure,
    Notice<TenderListUiRequest>? uiRequest,
  }) {
    return TenderListState(
      filter: filter ?? this.filter,
      status: status ?? this.status,
      tenders: tenders ?? this.tenders,
      total: total ?? this.total,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      failure: failure ?? this.failure,
      uiRequest: uiRequest ?? this.uiRequest,
    );
  }

  @override
  List<Object?> get props => [filter, status, tenders, total, page, hasMore, loadingMore, lastSyncedAt, failure, uiRequest];
}
