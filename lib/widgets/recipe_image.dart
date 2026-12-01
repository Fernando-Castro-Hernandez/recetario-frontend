import 'package:flutter/material.dart';

/// Foto de una receta desde internet. Si no hay URL o falla la descarga,
/// muestra un fondo suave con un ícono en lugar del error.
class RecipeImage extends StatelessWidget {
  final String? url;
  final double iconSize;

  const RecipeImage({super.key, required this.url, this.iconSize = 48});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url ?? '', // una URL vacía falla y cae en errorBuilder
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      // Mientras descarga, el mismo fondo con un indicador
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return _Placeholder(
          child: SizedBox(
            width: iconSize / 2,
            height: iconSize / 2,
            child: const CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => _Placeholder(
        child: Icon(
          Icons.restaurant,
          size: iconSize,
          color: Theme.of(context).colorScheme.tertiary,
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  final Widget child;

  const _Placeholder({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.tertiaryContainer.withValues(alpha: 0.5),
      alignment: Alignment.center,
      child: child,
    );
  }
}
