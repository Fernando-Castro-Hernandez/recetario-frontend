import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/recipe_api.dart';
import '../utils/text_utils.dart';
import '../widgets/recipe_card.dart';
import '../widgets/recipe_image.dart';
import 'recipe_form_screen.dart';

/// Detalle de una receta. Regresa `true` al cerrar si la receta cambió
/// (se editó o se borró), para que la lista se vuelva a cargar.
class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final _api = RecipeApi();

  // Copia local: después de editar mostramos la versión nueva sin salir
  late Recipe _recipe = widget.recipe;
  bool _changed = false;
  bool _isDeleting = false;

  Future<void> _edit() async {
    final updated = await Navigator.push<Recipe>(
      context,
      MaterialPageRoute(builder: (_) => RecipeFormScreen(recipe: _recipe)),
    );
    if (updated == null) return;
    setState(() {
      _recipe = updated;
      _changed = true;
    });
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar receta?'),
        content: Text('"${_recipe.name}" se borrará y no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isDeleting = true);
    try {
      await _api.deleteRecipe(_recipe.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Se eliminó "${_recipe.name}".')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo eliminar: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ingredients = TextUtils.splitLines(_recipe.ingredients);
    final steps = TextUtils.splitLines(_recipe.instructions)
        .map(TextUtils.stripStepNumber)
        .toList();

    // PopScope: al regresar con la flecha también avisamos si hubo cambios
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _changed);
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 260,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: RecipeImage(url: _recipe.imageUrl, iconSize: 72),
              ),
              actions: [
                IconButton.filledTonal(
                  tooltip: 'Editar',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: _isDeleting ? null : _edit,
                ),
                IconButton.filledTonal(
                  tooltip: 'Eliminar',
                  icon: _isDeleting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_outline),
                  onPressed: _isDeleting ? null : _delete,
                ),
                const SizedBox(width: 8),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList.list(
                children: [
                  Text(
                    _recipe.name,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      CategoryTag(name: _recipe.category.name),
                      InfoLabel(
                          icon: Icons.timer_outlined,
                          text: '${_recipe.prepTime} min'),
                      InfoLabel(
                        icon: Icons.people_outline,
                        text: '${_recipe.servings} '
                            '${_recipe.servings == 1 ? 'porción' : 'porciones'}',
                      ),
                      if (_recipe.isQuick) const QuickBadge(),
                    ],
                  ),
                  if (_recipe.description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(_recipe.description, style: theme.textTheme.bodyLarge),
                  ],
                  const SizedBox(height: 24),
                  _SectionTitle(icon: Icons.shopping_basket_outlined, text: 'Ingredientes'),
                  const SizedBox(height: 8),
                  for (final ingredient in ingredients)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.circle, size: 8, color: theme.colorScheme.primary),
                          const SizedBox(width: 12),
                          Expanded(child: Text(ingredient)),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),
                  _SectionTitle(icon: Icons.menu_book_outlined, text: 'Preparación'),
                  const SizedBox(height: 8),
                  // Pasos numerados: el número sale de la posición en la lista
                  for (var i = 0; i < steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 13,
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            child: Text('${i + 1}', style: const TextStyle(fontSize: 13)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(steps[i]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SectionTitle({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, color: theme.colorScheme.secondary),
        const SizedBox(width: 8),
        Text(
          text,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
