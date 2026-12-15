part of 'tender_filter_bloc.dart';

final class TenderFilterState extends Equatable {
  const TenderFilterState({
    required this.draft,
    this.categories = const [],
    this.showAllCategories = false,
    this.count,
    this.counting = true,
  });

  /// İlk baxışda göstərilən kateqoriya sayı.
  static const collapsedCategoryCount = 6;

  final TenderFilter draft;

  /// Aktiv tender sayına görə azalan sırada.
  final List<TenderCategory> categories;
  final bool showAllCategories;

  /// Filtrə uyğun tender sayı.
  final int? count;
  final bool counting;

  List<TenderCategory> get visibleCategories {
    if (showAllCategories || categories.length <= collapsedCategoryCount) return categories;
    // Seçilmişlər gizlənməsin.
    final head = categories.take(collapsedCategoryCount).toList();
    final selectedTail = categories.skip(collapsedCategoryCount).where((c) => draft.categories.contains(c.code));
    return [...head, ...selectedTail];
  }

  int get hiddenCategoryCount => categories.length - visibleCategories.length;

  TenderFilterState copyWith({
    TenderFilter? draft,
    List<TenderCategory>? categories,
    bool? showAllCategories,
    int? count,
    bool? counting,
  }) {
    return TenderFilterState(
      draft: draft ?? this.draft,
      categories: categories ?? this.categories,
      showAllCategories: showAllCategories ?? this.showAllCategories,
      count: count ?? this.count,
      counting: counting ?? this.counting,
    );
  }

  @override
  List<Object?> get props => [draft, categories, showAllCategories, count, counting];
}
