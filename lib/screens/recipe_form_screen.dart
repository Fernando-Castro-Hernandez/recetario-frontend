import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/recipe_api.dart';
import '../utils/recipe_validators.dart';
import '../widgets/chef_kiss_dialog.dart';
import '../widgets/recipe_image.dart';

/// Una sola pantalla para crear y para editar.
/// Sin [recipe] crea una receta nueva; con [recipe] la edita.
/// Al guardar regresa la receta guardada (o null si el usuario canceló).
class RecipeFormScreen extends StatefulWidget {
  final Recipe? recipe;

  const RecipeFormScreen({super.key, this.recipe});

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _api = RecipeApi();

  // Cada campo arranca con el valor de la receta (si estamos editando)
  late final _nameCtrl = TextEditingController(text: widget.recipe?.name);
  late final _descriptionCtrl =
      TextEditingController(text: widget.recipe?.description);
  late final _prepTimeCtrl =
      TextEditingController(text: widget.recipe?.prepTime.toString());
  late final _servingsCtrl =
      TextEditingController(text: widget.recipe?.servings.toString());
  late final _imageUrlCtrl = TextEditingController(text: widget.recipe?.imageUrl);
  late final _ingredientsCtrl =
      TextEditingController(text: widget.recipe?.ingredients);
  late final _instructionsCtrl =
      TextEditingController(text: widget.recipe?.instructions);

  late Future<List<Category>> _categoriesFuture = _api.fetchCategories();
  late int? _categoryId = widget.recipe?.categoryId;

  // Errores que mandó el servidor, por campo: {"name": "El nombre es obligatorio"}
  Map<String, String> _serverErrors = {};
  bool _isSaving = false;

  bool get _isEditing => widget.recipe != null;

  /// Al escribir en un campo, su error del servidor ya no aplica.
  void _clearServerError(String field) {
    if (_serverErrors.containsKey(field)) {
      setState(() => _serverErrors = {..._serverErrors}..remove(field));
    }
  }

  Future<void> _save(List<Category> categories) async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final category = categories.firstWhere((c) => c.id == _categoryId);
    final imageUrl = _imageUrlCtrl.text.trim();
    final recipe = Recipe(
      id: widget.recipe?.id ?? 0, // al crear, el servidor asigna el id
      name: _nameCtrl.text.trim(),
      description: _descriptionCtrl.text.trim(),
      ingredients: _ingredientsCtrl.text.trim(),
      instructions: _instructionsCtrl.text.trim(),
      prepTime: int.parse(_prepTimeCtrl.text.trim()),
      servings: int.parse(_servingsCtrl.text.trim()),
      imageUrl: imageUrl.isEmpty ? null : imageUrl,
      categoryId: category.id,
      category: category,
    );

    setState(() => _isSaving = true);
    try {
      final saved = _isEditing
          ? await _api.updateRecipe(recipe.id, recipe)
          : await _api.createRecipe(recipe);
      if (!mounted) return;

      // El Chef manda un beso de chef y luego regresamos
      await showChefKissDialog(context);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Se guardó "${saved.name}".')),
      );
      Navigator.pop(context, saved);
    } on ApiValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _serverErrors = e.errors;
      });
      _showMessage(e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage('No se pudo guardar: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar receta' : 'Nueva receta')),
      // Sin categorías no se puede guardar, por eso el formulario espera a tenerlas
      body: FutureBuilder<List<Category>>(
        future: _categoriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _CategoriesError(
              onRetry: () => setState(
                  () => _categoriesFuture = _api.fetchCategories()),
            );
          }
          return _buildForm(snapshot.data ?? []);
        },
      ),
    );
  }

  Widget _buildForm(List<Category> categories) {
    // Si la categoría guardada ya no existe, el usuario debe elegir otra
    final selectedId =
        categories.any((c) => c.id == _categoryId) ? _categoryId : null;
    final imageUrl = _imageUrlCtrl.text.trim();

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 120,
            decoration: const InputDecoration(
              labelText: 'Nombre',
              prefixIcon: Icon(Icons.restaurant_menu),
            ),
            validator: RecipeValidators.name,
            forceErrorText: _serverErrors['name'],
            onChanged: (_) => _clearServerError('name'),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _descriptionCtrl,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 300,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Descripción (opcional)',
              prefixIcon: Icon(Icons.notes),
            ),
            validator: RecipeValidators.description,
            forceErrorText: _serverErrors['description'],
            onChanged: (_) => _clearServerError('description'),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            initialValue: selectedId,
            decoration: const InputDecoration(
              labelText: 'Categoría',
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: [
              for (final category in categories)
                DropdownMenuItem(value: category.id, child: Text(category.name)),
            ],
            validator: (value) => value == null ? 'Elige una categoría' : null,
            forceErrorText: _serverErrors['categoryId'],
            onChanged: (value) {
              setState(() => _categoryId = value);
              _clearServerError('categoryId');
            },
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _prepTimeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Minutos',
                    prefixIcon: Icon(Icons.timer_outlined),
                  ),
                  validator: RecipeValidators.positiveNumber,
                  forceErrorText: _serverErrors['prepTime'],
                  onChanged: (_) => _clearServerError('prepTime'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _servingsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Porciones',
                    prefixIcon: Icon(Icons.people_outline),
                  ),
                  validator: RecipeValidators.positiveNumber,
                  forceErrorText: _serverErrors['servings'],
                  onChanged: (_) => _clearServerError('servings'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _imageUrlCtrl,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'URL de la foto (opcional)',
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                  validator: RecipeValidators.imageUrl,
                  forceErrorText: _serverErrors['imageUrl'],
                  onChanged: (_) {
                    _clearServerError('imageUrl');
                    setState(() {}); // redibuja la vista previa
                  },
                ),
              ),
              const SizedBox(width: 12),
              // Vista previa: si la URL no sirve se ve el ícono de respaldo
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: RecipeImage(
                    url: imageUrl.startsWith('http') ? imageUrl : null,
                    iconSize: 28,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _ingredientsCtrl,
            minLines: 4,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            decoration: const InputDecoration(
              labelText: 'Ingredientes',
              helperText: 'Uno por renglón',
              alignLabelWithHint: true,
            ),
            validator: (v) => RecipeValidators.required(v, 'Los ingredientes'),
            forceErrorText: _serverErrors['ingredients'],
            onChanged: (_) => _clearServerError('ingredients'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _instructionsCtrl,
            minLines: 4,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            decoration: const InputDecoration(
              labelText: 'Preparación',
              helperText: 'Un paso por renglón',
              alignLabelWithHint: true,
            ),
            validator: (v) => RecipeValidators.required(v, 'La preparación'),
            forceErrorText: _serverErrors['instructions'],
            onChanged: (_) => _clearServerError('instructions'),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _isSaving ? null : () => _save(categories),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: Text(_isSaving ? 'Guardando...' : 'Guardar receta'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descriptionCtrl.dispose();
    _prepTimeCtrl.dispose();
    _servingsCtrl.dispose();
    _imageUrlCtrl.dispose();
    _ingredientsCtrl.dispose();
    _instructionsCtrl.dispose();
    super.dispose();
  }
}

class _CategoriesError extends StatelessWidget {
  final VoidCallback onRetry;

  const _CategoriesError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 56),
            const SizedBox(height: 12),
            const Text(
              'No se pudieron cargar las categorías.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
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
