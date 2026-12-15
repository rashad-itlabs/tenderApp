import '../models/category_model.dart';

abstract interface class CategoryService {
  /// `GET /categories`
  Future<List<CategoryModel>> fetchCategories();

  /// `GET /me/categories`
  Future<List<String>> fetchWatched();

  /// `PUT /me/categories`
  Future<void> saveWatched(List<String> codes);
}
