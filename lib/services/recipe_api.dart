import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/recipe.dart';

/// El servidor rechazó los datos (400). [errors] trae un mensaje por campo,
/// con el mismo nombre que en el JSON: {"name": "El nombre es obligatorio"}.
class ApiValidationException implements Exception {
  final String message;
  final Map<String, String> errors;

  const ApiValidationException(this.message, this.errors);

  @override
  String toString() => message;
}

/// Cualquier otra falla (sin conexión, 404, 500...) con un mensaje para el usuario.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Cliente HTTP del backend: la única parte de la app que conoce las URLs de la API.
class RecipeApi {
  static const _timeout = Duration(seconds: 10);
  static const _jsonHeaders = {'Content-Type': 'application/json; charset=utf-8'};

  Uri _url(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  // Decodificamos como UTF-8 para que acentos y ñ lleguen bien
  dynamic _decode(http.Response response) =>
      jsonDecode(utf8.decode(response.bodyBytes));

  Future<List<Recipe>> fetchRecipes() async {
    final response = await _send(() => http.get(_url('/recipes')));
    _checkStatus(response, 200);

    final List<dynamic> data = _decode(response);
    return data
        .map((json) => Recipe.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<Category>> fetchCategories() async {
    final response = await _send(() => http.get(_url('/categories')));
    _checkStatus(response, 200);

    final List<dynamic> data = _decode(response);
    return data
        .map((json) => Category.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<Recipe> createRecipe(Recipe recipe) async {
    final response = await _send(() => http.post(
          _url('/recipes'),
          headers: _jsonHeaders,
          body: jsonEncode(recipe.toJson()),
        ));
    _checkStatus(response, 201);
    return Recipe.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<Recipe> updateRecipe(int id, Recipe recipe) async {
    final response = await _send(() => http.put(
          _url('/recipes/$id'),
          headers: _jsonHeaders,
          body: jsonEncode(recipe.toJson()),
        ));
    _checkStatus(response, 200);
    return Recipe.fromJson(_decode(response) as Map<String, dynamic>);
  }

  Future<void> deleteRecipe(int id) async {
    final response = await _send(() => http.delete(_url('/recipes/$id')));
    _checkStatus(response, 200);
  }

  /// Hace la petición con tiempo límite y convierte "sin conexión" en un mensaje claro.
  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_timeout);
    } catch (_) {
      throw const ApiException(
          'No se pudo conectar con el servidor. Revisa tu conexión.');
    }
  }

  /// Si el código no es el esperado, lanza la excepción que corresponda.
  void _checkStatus(http.Response response, int expected) {
    if (response.statusCode == expected) return;

    if (response.statusCode == 400) {
      final errors = _readFieldErrors(response);
      throw ApiValidationException(
        errors.isEmpty
            ? 'El servidor rechazó los datos.'
            : 'Revisa los datos marcados.',
        errors,
      );
    }
    if (response.statusCode == 404) {
      throw const ApiException('La receta ya no existe.');
    }
    throw ApiException('El servidor respondió ${response.statusCode}.');
  }

  /// Lee {"errors": {"campo": "mensaje"}} del cuerpo del 400 (puede venir vacío).
  Map<String, String> _readFieldErrors(http.Response response) {
    try {
      final body = _decode(response);
      final errors = body is Map ? body['errors'] : null;
      if (errors is! Map) return {};
      return errors.map((key, value) => MapEntry('$key', '$value'));
    } catch (_) {
      return {};
    }
  }
}
