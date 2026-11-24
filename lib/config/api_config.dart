import 'package:flutter/foundation.dart' show kIsWeb;

/// Dirección del backend de Spring Boot.
///
/// Se puede cambiar al ejecutar, sin tocar el código:
///   flutter run --dart-define=API_URL=http://192.168.1.50:8090
class ApiConfig {
  static const String _fromCommandLine = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_fromCommandLine.isNotEmpty) return _fromCommandLine;
    // En web la app corre en tu PC (localhost).
    // El emulador de Android ve a tu PC en la dirección especial 10.0.2.2.
    return kIsWeb ? 'http://localhost:8090' : 'http://10.0.2.2:8090';
  }
}
