import 'package:flutter_test/flutter_test.dart';
import 'package:recetario_app/models/recipe.dart';
import 'package:recetario_app/utils/recipe_filter.dart';
import 'package:recetario_app/utils/recipe_validators.dart';
import 'package:recetario_app/utils/text_utils.dart';

// JSON con la misma forma que devuelve GET /recipes
Map<String, dynamic> recipeJson({
  int id = 1,
  String name = 'Sopa de champiñones',
  int categoryId = 3,
  String category = 'Cenas',
  int prepTime = 15,
  String? imageUrl,
}) {
  return {
    'recipeId': id,
    'name': name,
    'description': 'Cremosa',
    'ingredients': 'Champiñones\nCrema',
    'instructions': '1. Picar\n2. Hervir',
    'prepTime': prepTime,
    'servings': 4,
    'imageUrl': imageUrl,
    'categoryId': categoryId,
    'active': true,
    'category': {'categoryId': categoryId, 'category': category, 'active': true},
  };
}

void main() {
  group('Recipe JSON', () {
    test('fromJson lee todos los campos, incluida la foto nula', () {
      final recipe = Recipe.fromJson(recipeJson());
      expect(recipe.id, 1);
      expect(recipe.name, 'Sopa de champiñones');
      expect(recipe.imageUrl, isNull);
      expect(recipe.categoryId, 3);
      expect(recipe.category.name, 'Cenas');
    });

    test('toJson manda solo lo que el servidor espera', () {
      final recipe = Recipe.fromJson(recipeJson(imageUrl: 'https://x.com/a.jpg'));
      expect(recipe.toJson(), {
        'name': 'Sopa de champiñones',
        'description': 'Cremosa',
        'ingredients': 'Champiñones\nCrema',
        'instructions': '1. Picar\n2. Hervir',
        'prepTime': 15,
        'servings': 4,
        'imageUrl': 'https://x.com/a.jpg',
        'categoryId': 3,
      });
    });

    test('es "Rápida" con 20 minutos o menos', () {
      expect(Recipe.fromJson(recipeJson(prepTime: 20)).isQuick, isTrue);
      expect(Recipe.fromJson(recipeJson(prepTime: 21)).isQuick, isFalse);
    });
  });

  group('Búsqueda', () {
    test('ignora acentos y mayúsculas', () {
      expect(TextUtils.matchesSearch('Sopa de Champiñones', 'champinones'), isTrue);
      expect(TextUtils.matchesSearch('Arroz rojo', 'ARRÓZ'), isTrue);
      expect(TextUtils.matchesSearch('Arroz rojo', 'pollo'), isFalse);
    });

    test('búsqueda y categoría funcionan juntas', () {
      final recipes = [
        Recipe.fromJson(recipeJson(id: 1, name: 'Arroz rojo', categoryId: 2)),
        Recipe.fromJson(recipeJson(id: 2, name: 'Arroz con leche', categoryId: 4)),
        Recipe.fromJson(recipeJson(id: 3, name: 'Hot cakes', categoryId: 1)),
      ];
      expect(filterRecipes(recipes, '', null).length, 3);
      expect(filterRecipes(recipes, 'arroz', null).map((r) => r.id), [1, 2]);
      expect(filterRecipes(recipes, 'arroz', 4).map((r) => r.id), [2]);
      expect(filterRecipes(recipes, 'pollo', null), isEmpty);
    });
  });

  group('Renglones y pasos', () {
    test('splitLines quita renglones vacíos y espacios', () {
      expect(TextUtils.splitLines(' Arroz \n\nLeche\n'), ['Arroz', 'Leche']);
    });

    test('stripStepNumber quita la numeración escrita a mano', () {
      expect(TextUtils.stripStepNumber('1. Hierve el agua'), 'Hierve el agua');
      expect(TextUtils.stripStepNumber('2) Cuela'), 'Cuela');
      expect(TextUtils.stripStepNumber('Sirve frío'), 'Sirve frío');
    });
  });

  group('Validación del formulario', () {
    test('nombre obligatorio y máximo 120', () {
      expect(RecipeValidators.name('  '), isNotNull);
      expect(RecipeValidators.name('a' * 121), isNotNull);
      expect(RecipeValidators.name('Tacos'), isNull);
    });

    test('minutos y porciones mayores que cero', () {
      expect(RecipeValidators.positiveNumber(''), isNotNull);
      expect(RecipeValidators.positiveNumber('0'), isNotNull);
      expect(RecipeValidators.positiveNumber('abc'), isNotNull);
      expect(RecipeValidators.positiveNumber('15'), isNull);
    });

    test('la foto es opcional pero debe ser una URL', () {
      expect(RecipeValidators.imageUrl(''), isNull);
      expect(RecipeValidators.imageUrl('foto.jpg'), isNotNull);
      expect(RecipeValidators.imageUrl('https://x.com/a.jpg'), isNull);
    });
  });
}
