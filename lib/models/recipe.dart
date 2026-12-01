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
  final String ingredients; // un ingrediente por renglón
  final String instructions; // un paso por renglón
  final int prepTime; // minutos
  final int servings;
  final String? imageUrl; // puede no tener foto
  final int categoryId;
  final Category category;

  const Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.ingredients,
    required this.instructions,
    required this.prepTime,
    required this.servings,
    required this.imageUrl,
    required this.categoryId,
    required this.category,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final category = Category.fromJson(json['category'] as Map<String, dynamic>);
    return Recipe(
      id: json['recipeId'] as int,
      name: json['name'] as String,
      description: (json['description'] as String?) ?? '',
      ingredients: json['ingredients'] as String,
      instructions: json['instructions'] as String,
      prepTime: json['prepTime'] as int,
      servings: json['servings'] as int,
      imageUrl: json['imageUrl'] as String?,
      // Si el backend no manda categoryId suelto, lo tomamos de la categoría
      categoryId: (json['categoryId'] as int?) ?? category.id,
      category: category,
    );
  }

  /// Cuerpo para crear (POST) o editar (PUT). El servidor ignora recipeId,
  /// active y category, por eso no se mandan.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'ingredients': ingredients,
      'instructions': instructions,
      'prepTime': prepTime,
      'servings': servings,
      'imageUrl': imageUrl,
      'categoryId': categoryId,
    };
  }

  bool get isQuick => prepTime <= 20;
}
