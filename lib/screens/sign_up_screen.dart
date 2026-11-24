import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../utils/validators.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _isObscure = true;
  bool _isLoading = false;

  // En el registro SÍ damos mensajes específicos: aquí no hay riesgo de enumeración
  String _messageFor(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Ese correo ya tiene una cuenta. Inicia sesión.';
      case 'weak-password':
        return 'Firebase considera débil esa contraseña. Prueba otra.';
      case 'invalid-email':
        return 'El correo no tiene un formato válido.';
      case 'network-request-failed':
        return 'Sin conexión. Revisa tu internet e intenta de nuevo.';
      case 'operation-not-allowed':
        return 'El registro con correo no está habilitado en Firebase.';
      default:
        return 'No se pudo crear la cuenta. Intenta de nuevo.';
    }
  }

  Future<void> _onSignUp() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _authService.signUp(_emailCtrl.text.trim(), _passCtrl.text);
      if (!mounted) return;
      // Avisamos y regresamos al login
      Navigator.pop(context);
      messenger.showSnackBar(
        const SnackBar(content: Text('Cuenta creada. Ya puedes iniciar sesión.')),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      messenger.showSnackBar(SnackBar(content: Text(_messageFor(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo institucional',
                    hintText: 'tu.nombre${Validators.institutionalDomain}',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa tu correo';
                    }
                    if (!Validators.isInstitutionalEmail(value)) {
                      return 'Usa tu correo ${Validators.institutionalDomain}';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _isObscure,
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
                  validator: (value) => Validators.isStrongPassword(value ?? '')
                      ? null
                      : 'La contraseña no cumple todas las reglas',
                ),
                const SizedBox(height: 12),
                // Reglas visibles que se palomean mientras escribes
                _PasswordRulesChecklist(controller: _passCtrl),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirmCtrl,
                  obscureText: _isObscure,
                  decoration: const InputDecoration(
                    labelText: 'Confirmar contraseña',
                    prefixIcon: Icon(Icons.lock_reset),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == _passCtrl.text
                      ? null
                      : 'Las contraseñas no coinciden',
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isLoading ? null : _onSignUp,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 3),
                        )
                      : const Text('Crear cuenta', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }
}

/// Se redibuja sola cada vez que cambia el texto de la contraseña.
class _PasswordRulesChecklist extends StatelessWidget {
  final TextEditingController controller;

  const _PasswordRulesChecklist({required this.controller});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final password = controller.text;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final rule in Validators.passwordRules)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(
                      rule.isMetBy(password)
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 18,
                      color: rule.isMetBy(password)
                          ? Colors.green
                          : colors.outline,
                    ),
                    const SizedBox(width: 8),
                    Text(rule.label),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
