import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../theme/app_theme.dart';
import 'recipe_image.dart';

/// Tarjeta del catálogo: foto arriba y los datos principales abajo.
class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const RecipeCard({super.key, required this.recipe, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // La foto ocupa el espacio que sobra; el texto, lo que necesita
            Expanded(
              child: Stack(
                children: [
                  RecipeImage(url: recipe.imageUrl),
                  if (recipe.isQuick)
                    const Positioned(top: 8, left: 8, child: QuickBadge()),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  CategoryTag(name: recipe.category.name),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      InfoLabel(icon: Icons.timer_outlined, text: '${recipe.prepTime} min'),
                      const SizedBox(width: 10),
                      InfoLabel(icon: Icons.people_outline, text: '${recipe.servings}'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Insignia naranja para recetas de 20 minutos o menos.
class QuickBadge extends StatelessWidget {
  const QuickBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.quickOrange,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bolt, size: 14, color: AppTheme.brown),
          SizedBox(width: 2),
          Text(
            'Rápida',
            style: TextStyle(
              color: AppTheme.brown,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Etiqueta pequeña con el nombre de la categoría (verde salvia).
class CategoryTag extends StatelessWidget {
  final String name;

  const CategoryTag({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colors.secondary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        name,
        style: TextStyle(
          color: colors.secondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Ícono pequeño con un texto: "⏱ 15 min", "👥 4".
class InfoLabel extends StatelessWidget {
  final IconData icon;
  final String text;

  const InfoLabel({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.tertiary),
        const SizedBox(width: 4),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
