/// Las llaves del JSON salen de los getters de Recipe.java y Category.java,
/// por eso deben escribirse exactamente igual (mayúsculas incluidas).
class Category {
  final int id;
  final String name;

  const Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['categoryId'] as int,
      name: json['category'] as String,
    );
  }
}

class Recipe {
  final int id;
  final String name;
  final String description;
  final String ingredients;
  final String instructions;
  final int prepTime; // minutos
  final int servings;
  final Category category;

  const Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.ingredients,
    required this.instructions,
    required this.prepTime,
    required this.servings,
    required this.category,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['recipeId'] as int,
      name: json['name'] as String,
      description: (json['description'] as String?) ?? '',
      ingredients: json['ingredients'] as String,
      instructions: json['instructions'] as String,
      prepTime: json['prepTime'] as int,
      servings: json['servings'] as int,
      category: Category.fromJson(json['category'] as Map<String, dynamic>),
    );
  }
}
