/// Reglas del formulario de recetas. Son las mismas que valida el backend,
/// así el usuario ve el error antes de mandar la petición.
/// Cada función regresa el mensaje de error, o null si el valor es válido.
class RecipeValidators {
  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'El nombre es obligatorio';
    if (text.length > 120) return 'Máximo 120 caracteres';
    return null;
  }

  static String? description(String? value) {
    if ((value?.trim() ?? '').length > 300) return 'Máximo 300 caracteres';
    return null;
  }

  static String? required(String? value, String label) {
    if ((value?.trim() ?? '').isEmpty) return '$label es obligatorio';
    return null;
  }

  /// Para minutos y porciones: un número entero mayor que cero.
  static String? positiveNumber(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null) return 'Escribe un número';
    if (number <= 0) return 'Debe ser mayor que 0';
    return null;
  }

  static String? imageUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null; // la foto es opcional
    if (text.length > 500) return 'Máximo 500 caracteres';
    if (!text.startsWith('http://') && !text.startsWith('https://')) {
      return 'Debe empezar con http:// o https://';
    }
    return null;
  }
}
