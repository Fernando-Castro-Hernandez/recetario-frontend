import '../models/recipe.dart';
import 'text_utils.dart';

/// Aplica la búsqueda por nombre y el filtro de categoría al mismo tiempo.
/// [categoryId] en null significa "Todas".
List<Recipe> filterRecipes(List<Recipe> recipes, String query, int? categoryId) {
  return recipes.where((recipe) {
    final matchesCategory = categoryId == null || recipe.categoryId == categoryId;
    final matchesName = TextUtils.matchesSearch(recipe.name, query);
    return matchesCategory && matchesName;
  }).toList();
}
