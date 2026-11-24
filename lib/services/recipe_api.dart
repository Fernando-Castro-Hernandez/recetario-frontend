import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/recipe.dart';

/// Cliente HTTP del backend: la única parte de la app que conoce las URLs de la API.
class RecipeApi {
  Future<List<Recipe>> fetchRecipes() async {
    final response = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/recipes'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('El servidor respondió ${response.statusCode}');
    }

    // Decodificamos como UTF-8 para que acentos y ñ lleguen bien
    final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
    return data
        .map((json) => Recipe.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
