import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:rive/rive.dart' show RiveNative;

import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/recipes_screen.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  // Prepara el puente con Android antes de usar plugins nativos como Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // firebase_options.dart lo generó `flutterfire configure` (ignorado por Git)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Carga el motor nativo de Rive (necesario desde la versión 0.14)
  await RiveNative.init();

  runApp(const RecetarioApp());
}

class RecetarioApp extends StatelessWidget {
  const RecetarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recetario',
      debugShowCheckedModeBanner: false,
      // Tema provisional: la identidad visual definitiva llega después del Hito 1
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE76F51)),
      ),
      // Si ya hay una sesión abierta, entra directo a las recetas
      home: AuthService().currentUser == null
          ? const LoginScreen()
          : const RecipesScreen(),
    );
  }
}
