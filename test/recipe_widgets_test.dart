import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recetario_app/models/recipe.dart';
import 'package:recetario_app/screens/recipe_detail_screen.dart';
import 'package:recetario_app/theme/app_theme.dart';
import 'package:recetario_app/widgets/recipe_card.dart';

// Receta de prueba con nombre largo para revisar que nada se desborde
final recipe = Recipe.fromJson({
  'recipeId': 1,
  'name': 'Sopa cremosa de champiñones con elote y queso de la abuela',
  'description': 'Cremosa',
  'ingredients': 'Champiñones\nCrema',
  'instructions': '1. Picar\n2. Hervir',
  'prepTime': 15,
  'servings': 4,
  'imageUrl': null,
  'categoryId': 3,
  'active': true,
  'category': {'categoryId': 3, 'category': 'Cenas', 'active': true},
});

void main() {
  testWidgets('la tarjeta cabe en una columna del catálogo', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(
          // Mismo tamaño que una celda del grid en un celular de 360 px
          child: SizedBox(
            width: 158,
            height: 250,
            child: RecipeCard(recipe: recipe, onTap: () {}),
          ),
        ),
      ),
    ));
    await tester.pump();

    expect(find.text('Rápida'), findsOneWidget);
    expect(find.text('Cenas'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el detalle muestra ingredientes y pasos numerados', (tester) async {
    // Pantalla de celular (360 x 800) para que quepan todos los pasos
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: RecipeDetailScreen(recipe: recipe),
    ));
    await tester.pump();

    expect(find.text('Champiñones'), findsOneWidget);
    // "1. Picar" se muestra como el paso 1 con el texto "Picar"
    expect(find.text('Picar'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
