import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/auth_service.dart';
import '../services/recipe_api.dart';
import 'login_screen.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final _api = RecipeApi();
  final _authService = AuthService();

  // El Future se guarda aquí (no se crea dentro de build) para no pedir
  // las recetas otra vez cada vez que la pantalla se redibuja.
  late Future<List<Recipe>> _recipesFuture = _api.fetchRecipes();

  void _reload() {
    setState(() => _recipesFuture = _api.fetchRecipes());
  }

  Future<void> _logout() async {
    await _authService.signOut();
    if (!mounted) return;
    // Borra todo el historial: no se puede regresar con la flecha
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis recetas'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: FutureBuilder<List<Recipe>>(
        future: _recipesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _ServerErrorView(onRetry: _reload);
          }

          final recipes = snapshot.data ?? [];
          if (recipes.isEmpty) {
            return const Center(child: Text('Aún no hay recetas.'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              _reload();
              await _recipesFuture;
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: recipes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _RecipeCard(recipe: recipes[index]),
            ),
          );
        },
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final Recipe recipe;

  const _RecipeCard({required this.recipe});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(recipe.name, style: theme.textTheme.titleMedium),
            if (recipe.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(recipe.description, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(
                  avatar: const Icon(Icons.restaurant_menu, size: 16),
                  label: Text(recipe.category.name),
                  visualDensity: VisualDensity.compact,
                ),
                _InfoLabel(icon: Icons.timer_outlined, text: '${recipe.prepTime} min'),
                _InfoLabel(
                  icon: Icons.people_outline,
                  text: '${recipe.servings} ${recipe.servings == 1 ? 'porción' : 'porciones'}',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoLabel extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoLabel({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 4),
        Text(text),
      ],
    );
  }
}

/// Se muestra cuando el backend no responde, en lugar de "ClientException: Failed to fetch".
class _ServerErrorView extends StatelessWidget {
  final VoidCallback onRetry;

  const _ServerErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 64),
            const SizedBox(height: 16),
            Text('Servidor no disponible',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(
              'Revisa que el backend esté encendido y que tengas conexión.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
