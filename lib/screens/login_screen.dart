import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

import '../services/auth_service.dart';
import '../widgets/forgot_password_dialog.dart';
import 'recipes_screen.dart';
import 'sign_up_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // OWASP: un solo mensaje para cualquier falla de credenciales.
  // Así nadie puede averiguar qué correos tienen cuenta.
  static const _genericError =
      'Credenciales inválidas. Verifica tu correo y contraseña.';
  static const _googleError =
      'No se pudo iniciar sesión con Google. Intenta de nuevo.';

  final _authService = AuthService();

  // Rive: el archivo del Chef, el controlador que lo anima y sus propiedades.
  // Las propiedades viven en el "view model" del archivo (ChefVM): la app
  // escribe un valor y la máquina de estados del Chef reacciona (data binding).
  File? _riveFile;
  RiveWidgetController? _riveController;
  ViewModelInstance? _chef;
  ViewModelInstanceBoolean? _isChecking; // mira lo que escribes
  ViewModelInstanceBoolean? _isHandsUp; // se baja el gorro para no ver
  ViewModelInstanceTrigger? _trigSuccess; // festeja
  ViewModelInstanceTrigger? _trigFail; // cara de "yo no fui"
  ViewModelInstanceNumber? _numLook; // hacia dónde mira (0 a 100)

  Timer? _typingDebounce;

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _isObscure = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  @override
  void initState() {
    super.initState();
    _loadChef();
    _emailFocus.addListener(() {
      if (_emailFocus.hasFocus) {
        _isHandsUp?.value = false;
        _numLook?.value = 50;
      }
    });
    _passwordFocus.addListener(() {
      _isHandsUp?.value = _passwordFocus.hasFocus;
    });
  }

  Future<void> _loadChef() async {
    // El Chef es nuestra mascota, hecha con la Rive CLI (proyecto recetario-chef-fable)
    final file = await File.asset(
      'assets/rive/chef.riv',
      riveFactory: Factory.rive,
    );
    if (file == null) return;
    if (!mounted) {
      file.dispose();
      return;
    }

    // El controlador usa el artboard y la máquina de estados por defecto
    // del archivo ("Chef" y "Login Machine")
    final controller = RiveWidgetController(file);
    final chef = controller.dataBind(DataBind.auto());

    setState(() {
      _riveFile = file;
      _riveController = controller;
      _chef = chef;
      // Los nombres deben coincidir con los del view model del archivo
      _isChecking = chef.boolean('isChecking');
      _isHandsUp = chef.boolean('isHandsUp');
      _trigSuccess = chef.trigger('trigSuccess');
      _trigFail = chef.trigger('trigFail');
      _numLook = chef.number('numLook');
    });
  }

  void _onEmailChanged(String value) {
    _isChecking?.value = true;
    // La mirada sigue al texto: 80 caracteres = extremo derecho
    _numLook?.value = (value.length / 80.0 * 100.0).clamp(0.0, 100.0);

    // Si deja de escribir 3 segundos, el Chef deja de mirar
    _typingDebounce?.cancel();
    _typingDebounce = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      _isChecking?.value = false;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onLogin() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;

    // Teclado cerrado y Chef en posición neutral
    FocusScope.of(context).unfocus();
    _typingDebounce?.cancel();
    _isChecking?.value = false;
    _isHandsUp?.value = false;
    _numLook?.value = 50.0;

    // OWASP: en el login solo revisamos que no estén vacíos (sin pistas de formato)
    if (email.isEmpty || pass.isEmpty) {
      _trigFail?.trigger();
      _showMessage('Ingresa tu correo y tu contraseña.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _authService.signIn(email, pass);
      if (!mounted) return;
      setState(() => _isLoading = false);

      // Éxito: el Chef festeja y esperamos a que termine su animación
      _trigSuccess?.trigger();
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RecipesScreen()),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _trigFail?.trigger();
      // La falta de internet no revela nada de la cuenta, por eso sí se distingue
      _showMessage(e.code == 'network-request-failed'
          ? 'Sin conexión. Revisa tu internet e intenta de nuevo.'
          : _genericError);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _trigFail?.trigger();
      _showMessage(_genericError);
    }
  }

  Future<void> _onGoogleLogin() async {
    // Teclado cerrado y Chef en posición neutral (igual que en _onLogin)
    FocusScope.of(context).unfocus();
    _typingDebounce?.cancel();
    _isChecking?.value = false;
    _isHandsUp?.value = false;
    _numLook?.value = 50.0;

    setState(() => _isGoogleLoading = true);
    try {
      final signedIn = await _authService.signInWithGoogle();
      if (!mounted) return;
      setState(() => _isGoogleLoading = false);

      // Cerró la ventana de Google: no es un error, el Chef no reacciona
      if (!signedIn) {
        _showMessage('Inicio con Google cancelado.');
        return;
      }

      // Mismo festejo y misma espera que el login con correo
      _trigSuccess?.trigger();
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RecipesScreen()),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isGoogleLoading = false);
      _trigFail?.trigger();
      if (e.code == 'network-request-failed') {
        _showMessage('Sin conexión. Revisa tu internet e intenta de nuevo.');
      } else if (e.code == 'account-exists-with-different-credential') {
        // Google ya comprobó que el correo es suyo, así que avisarle no
        // revela nada a un extraño
        _showMessage(
          'Ese correo ya tiene cuenta con contraseña. '
          'Entra con tu correo y contraseña.',
        );
      } else {
        _showMessage(_googleError);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isGoogleLoading = false);
      _trigFail?.trigger();
      _showMessage(_googleError);
    }
  }

  void _openForgotPassword() {
    showDialog<void>(
      context: context,
      builder: (_) => ForgotPasswordDialog(initialEmail: _emailCtrl.text.trim()),
    );
  }

  void _openSignUp() {
    // push (no pushReplacement): el usuario puede regresar al login
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SignUpScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 220,
                // Mientras el archivo carga, el espacio queda reservado
                child: _riveController == null
                    ? null
                    : RiveWidget(
                        controller: _riveController!,
                        fit: Fit.contain,
                      ),
              ),
              const SizedBox(height: 8),
              Text(
                'Recetario',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _emailCtrl,
                focusNode: _emailFocus,
                onChanged: _onEmailChanged,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Correo',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passCtrl,
                focusNode: _passwordFocus,
                obscureText: _isObscure,
                onSubmitted: (_) => _onLogin(),
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: _isObscure ? 'Mostrar' : 'Ocultar',
                    onPressed: () => setState(() => _isObscure = !_isObscure),
                    icon: Icon(
                      _isObscure ? Icons.visibility : Icons.visibility_off,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _openForgotPassword,
                  child: const Text('¿Olvidaste tu contraseña?'),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _isLoading || _isGoogleLoading ? null : _onLogin,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : const Text('Iniciar sesión', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _isLoading || _isGoogleLoading ? null : _onGoogleLogin,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                // Ícono de Material, sin imágenes externas del logo de Google
                icon: _isGoogleLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.g_mobiledata, size: 32),
                label: const Text(
                  'Continuar con Google',
                  style: TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿No tienes cuenta?'),
                  TextButton(
                    onPressed: _openSignUp,
                    child: const Text('Regístrate'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _typingDebounce?.cancel();
    // Liberar los recursos nativos de Rive
    _chef?.dispose();
    _riveController?.dispose();
    _riveFile?.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }
}
