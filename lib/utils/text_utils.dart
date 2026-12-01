/// Funciones de texto sin Flutter: fáciles de probar con `flutter test`.
class TextUtils {
  static const _withAccent = 'áàäâéèëêíìïîóòöôúùüûñç';
  static const _withoutAccent = 'aaaaeeeeiiiioooouuuunc';

  /// Minúsculas y sin acentos: "Champiñones" → "champinones".
  static String normalize(String text) {
    final lower = text.toLowerCase().trim();
    final buffer = StringBuffer();
    for (final char in lower.split('')) {
      final index = _withAccent.indexOf(char);
      buffer.write(index == -1 ? char : _withoutAccent[index]);
    }
    return buffer.toString();
  }

  /// ¿El texto contiene la búsqueda? Sin importar mayúsculas ni acentos.
  static bool matchesSearch(String text, String query) {
    return normalize(text).contains(normalize(query));
  }

  /// Parte un texto de varios renglones y quita los renglones vacíos.
  static List<String> splitLines(String text) {
    return text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  /// Quita la numeración que el usuario haya escrito ("1. ", "2) ", "3 - "),
  /// porque la pantalla de detalle ya numera los pasos.
  static String stripStepNumber(String step) {
    return step.replaceFirst(RegExp(r'^\d+\s*[.)\-:]\s*'), '');
  }
}
