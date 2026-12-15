part of 'categories_bloc.dart';

sealed class CategoriesEvent extends Equatable {
  const CategoriesEvent();

  @override
  List<Object?> get props => [];
}

final class CategoriesStarted extends CategoriesEvent {
  const CategoriesStarted();
}

final class CategoryToggled extends CategoriesEvent {
  const CategoryToggled(this.code);

  final CategoryCode code;

  @override
  List<Object?> get props => [code];
}

final class CategoriesSaved extends CategoriesEvent {
  const CategoriesSaved();
}
