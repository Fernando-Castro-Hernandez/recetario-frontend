import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class ForgotPasswordDialog extends StatefulWidget {
  final String initialEmail;

  const ForgotPasswordDialog({super.key, this.initialEmail = ''});

  @override
  State<ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<ForgotPasswordDialog> {
  // OWASP: el mismo mensaje exista o no la cuenta
  static const _sentMessage =
      'Si el correo está registrado, te llegará un enlace para crear una '
      'nueva contraseña. Revisa también tu carpeta de spam.';

  final _authService = AuthService();
  late final TextEditingController _emailCtrl =
      TextEditingController(text: widget.initialEmail);

  bool _isSending = false;
  String? _error;

  Future<void> _send() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Ingresa un correo válido');
      return;
    }

    setState(() {
      _isSending = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _authService.sendPasswordReset(email);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      if (e.code == 'network-request-failed') {
        setState(() {
          _isSending = false;
          _error = 'Sin conexión. Intenta de nuevo.';
        });
        return;
      }
      if (e.code == 'invalid-email') {
        setState(() {
          _isSending = false;
          _error = 'Ingresa un correo válido';
        });
        return;
      }
      // Cualquier otro caso (incluido "no existe") recibe el mismo mensaje
    }
    if (!mounted) return;
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text(_sentMessage)));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Recuperar contraseña'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Te enviaremos un enlace a tu correo.'),
          const SizedBox(height: 16),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            autofocus: widget.initialEmail.isEmpty,
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(
              labelText: 'Correo',
              errorText: _error,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSending ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _isSending ? null : _send,
          child: _isSending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Enviar'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }
}
