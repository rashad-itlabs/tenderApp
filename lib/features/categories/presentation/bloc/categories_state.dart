part of 'categories_bloc.dart';

enum CategoriesMessage { limitReached, saved }

final class CategoriesState extends Equatable {
  const CategoriesState({
    this.status = LoadStatus.initial,
    this.categories = const [],
    this.selected = const {},
    this.initial = const {},
    this.limit,
    this.subscription,
    this.saveStatus = FormStatus.initial,
    this.failure,
    this.message,
    this.actionFailure,
  });

  final LoadStatus status;
  final List<TenderCategory> categories;
  final Set<CategoryCode> selected;

  /// Serverdə saxlanmış seçim.
  final Set<CategoryCode> initial;
  /// Neçə kateqoriya seçmək olar; `null` — limitsiz.
  final int? limit;
  final Subscription? subscription;
  final FormStatus saveStatus;
  final Failure? failure;
  final Notice<CategoriesMessage>? message;
  final Notice<Failure>? actionFailure;

  bool get isUnlimited => limit == null;

  bool get isLimitReached => limit != null && selected.length >= limit!;

  bool get hasChanges => selected.length != initial.length || !selected.containsAll(initial);

  CategoriesState copyWith({
    LoadStatus? status,
    Set<CategoryCode>? selected,
    Set<CategoryCode>? initial,
    FormStatus? saveStatus,
    Failure? failure,
    Notice<CategoriesMessage>? message,
    Notice<Failure>? actionFailure,
  }) {
    return CategoriesState(
      status: status ?? this.status,
      categories: categories,
      selected: selected ?? this.selected,
      initial: initial ?? this.initial,
      limit: limit,
      subscription: subscription,
      saveStatus: saveStatus ?? this.saveStatus,
      failure: failure ?? this.failure,
      message: message ?? this.message,
      actionFailure: actionFailure ?? this.actionFailure,
    );
  }

  @override
  List<Object?> get props =>
      [status, categories, selected, initial, limit, subscription, saveStatus, failure, message, actionFailure];
}
