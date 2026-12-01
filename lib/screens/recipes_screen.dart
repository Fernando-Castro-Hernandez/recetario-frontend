import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/auth_service.dart';
import '../services/recipe_api.dart';
import '../utils/recipe_filter.dart';
import '../widgets/recipe_card.dart';
import 'login_screen.dart';
import 'recipe_detail_screen.dart';
import 'recipe_form_screen.dart';
import 'settings_screen.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final _api = RecipeApi();
  final _authService = AuthService();
  final _searchCtrl = TextEditingController();

  // Los Future se guardan aquí (no se crean dentro de build) para no pedir
  // los datos otra vez cada vez que la pantalla se redibuja.
  late Future<List<Recipe>> _recipesFuture = _api.fetchRecipes();
  // Si fallan las categorías, solo se muestra el chip "Todas"
  late Future<List<Category>> _categoriesFuture = _loadCategories();

  String _query = '';
  int? _selectedCategoryId; // null = "Todas"

  Future<List<Category>> _loadCategories() async {
    try {
      return await _api.fetchCategories();
    } catch (_) {
      return [];
    }
  }

  void _reload() {
    setState(() {
      _recipesFuture = _api.fetchRecipes();
      _categoriesFuture = _loadCategories();
    });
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

  Future<void> _openNewRecipe() async {
    final saved = await Navigator.push<Recipe>(
      context,
      MaterialPageRoute(builder: (_) => const RecipeFormScreen()),
    );
    if (saved != null) _reload();
  }

  Future<void> _openDetail(Recipe recipe) async {
    // El detalle regresa true si la receta se editó o se borró
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: recipe)),
    );
    if (changed == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis recetas'),
        actions: [
          // Configuración: el gafete con los datos del usuario
          IconButton(
            tooltip: 'Perfil',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewRecipe,
        icon: const Icon(Icons.add),
        label: const Text('Nueva receta'),
      ),
      body: FutureBuilder<List<Recipe>>(
        future: _recipesFuture,
        builder: (context, snapshot) {
          // Al recargar, FutureBuilder conserva los datos anteriores:
          // el círculo de carga solo aparece la primera vez
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _ServerErrorView(onRetry: _reload);
          }

          final recipes = snapshot.data ?? [];
          if (recipes.isEmpty) {
            return _refreshable(const _EmptyView(
              icon: Icons.menu_book_outlined,
              text: 'Aún no hay recetas. ¡Crea la primera!',
            ));
          }

          final filtered = filterRecipes(recipes, _query, _selectedCategoryId);
          return Column(
            children: [
              _buildSearchBar(),
              _buildCategoryChips(),
              Expanded(
                child: _refreshable(filtered.isEmpty
                    ? const _EmptyView(
                        icon: Icons.search_off,
                        text: 'No hay resultados con esa búsqueda.',
                      )
                    : _buildGrid(filtered)),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Envuelve el contenido para poder recargar jalando hacia abajo.
  Widget _refreshable(Widget child) {
    return RefreshIndicator(
      onRefresh: () async {
        _reload();
        // Si falla, el FutureBuilder ya muestra "Servidor no disponible"
        try {
          await _recipesFuture;
        } catch (_) {}
      },
      child: child,
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: SearchBar(
        controller: _searchCtrl,
        hintText: 'Buscar receta',
        leading: const Icon(Icons.search),
        elevation: const WidgetStatePropertyAll(1),
        backgroundColor: const WidgetStatePropertyAll(Colors.white),
        onChanged: (value) => setState(() => _query = value),
        trailing: [
          if (_query.isNotEmpty)
            IconButton(
              tooltip: 'Borrar búsqueda',
              icon: const Icon(Icons.close),
              onPressed: () {
                _searchCtrl.clear();
                setState(() => _query = '');
              },
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return FutureBuilder<List<Category>>(
      future: _categoriesFuture,
      builder: (context, snapshot) {
        final categories = snapshot.data ?? [];
        return SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _categoryChip('Todas', null),
              for (final category in categories)
                _categoryChip(category.name, category.id),
            ],
          ),
        );
      },
    );
  }

  Widget _categoryChip(String label, int? categoryId) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _selectedCategoryId == categoryId,
        onSelected: (_) => setState(() => _selectedCategoryId = categoryId),
      ),
    );
  }

  Widget _buildGrid(List<Recipe> recipes) {
    return GridView.builder(
      // Siempre se puede jalar para recargar, aunque haya pocas tarjetas
      physics: const AlwaysScrollableScrollPhysics(),
      // Abajo dejamos espacio para que el botón flotante no tape tarjetas
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 250, // alto fijo de cada tarjeta
      ),
      itemCount: recipes.length,
      itemBuilder: (context, index) => RecipeCard(
        recipe: recipes[index],
        onTap: () => _openDetail(recipes[index]),
      ),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }
}

/// Mensaje con ícono para cuando no hay nada que mostrar.
/// Es una lista para que el "jalar para recargar" siga funcionando.
class _EmptyView extends StatelessWidget {
  final IconData icon;
  final String text;

  const _EmptyView({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.tertiary;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(32, 80, 32, 32),
      children: [
        Icon(icon, size: 72, color: color),
        const SizedBox(height: 16),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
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
