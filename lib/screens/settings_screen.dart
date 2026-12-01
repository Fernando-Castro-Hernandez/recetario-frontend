import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/auth_service.dart';
import '../utils/date_format.dart';
import 'login_screen.dart';

/// Configuración: muestra el gafete del usuario y permite cerrar sesión.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await AuthService().signOut();
    if (!context.mounted) return;
    // Borra todo el historial: no se puede regresar con la flecha
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // El usuario que inició sesión; Firebase lo guarda en memoria
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              // En pantallas anchas (web) el gafete no se estira de más
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (user == null)
                    const Text(
                      'No hay una sesión activa.',
                      textAlign: TextAlign.center,
                    )
                  else
                    _ProfileBadge(user: user),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => _logout(context),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      backgroundColor: Theme.of(context).colorScheme.error,
                      foregroundColor: Theme.of(context).colorScheme.onError,
                    ),
                    icon: const Icon(Icons.logout),
                    label: const Text(
                      'Cerrar sesión',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El gafete: una tarjeta como las de identificación del trabajo.
class _ProfileBadge extends StatelessWidget {
  const _ProfileBadge({required this.user});

  final User user;

  /// Con qué inició sesión, según los proveedores que Firebase tiene ligados.
  String get _providerName {
    final ids = user.providerData.map((p) => p.providerId).toList();
    final names = [
      if (ids.contains('google.com')) 'Google',
      if (ids.contains('password')) 'Correo y contraseña',
    ];
    return names.isEmpty ? 'Desconocido' : names.join(' y ');
  }

  void _copyUid(BuildContext context) {
    Clipboard.setData(ClipboardData(text: user.uid));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('UID copiado.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final email = user.email ?? 'Sin correo';
    final name = user.displayName;

    return Card(
      color: scheme.surface,
      elevation: 3,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Encabezado de color con el avatar encimado a la mitad
          Stack(
            alignment: Alignment.topCenter,
            children: [
              Container(
                width: double.infinity,
                height: 100,
                color: scheme.primary,
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    // La ranura por donde pasaría el listón del gafete
                    Container(
                      width: 48,
                      height: 8,
                      decoration: BoxDecoration(
                        color: scheme.onPrimary.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'RECETARIO · GAFETE DE COCINA',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimary,
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 52),
                child: _Avatar(photoUrl: user.photoURL, email: email),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (name != null && name.isNotEmpty)
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                Text(
                  email,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Center(child: _VerifiedChip(verified: user.emailVerified)),
                const SizedBox(height: 16),
                const Divider(),
                _BadgeRow(
                  icon: _providerName.contains('Google')
                      ? Icons.g_mobiledata
                      : Icons.email_outlined,
                  label: 'Inició con',
                  value: _providerName,
                ),
                _BadgeRow(
                  icon: Icons.cake_outlined,
                  label: 'Cuenta creada',
                  value: formatDateEs(user.metadata.creationTime),
                ),
                _BadgeRow(
                  icon: Icons.login,
                  label: 'Último acceso',
                  value: formatDateEs(user.metadata.lastSignInTime),
                ),
                const Divider(),
                const SizedBox(height: 4),
                Text('UID', style: theme.textTheme.labelMedium),
                Row(
                  children: [
                    Expanded(
                      // SelectableText: se puede seleccionar con el dedo
                      child: SelectableText(
                        user.uid,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontFamily: 'monospace'),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Copiar UID',
                      icon: const Icon(Icons.copy),
                      onPressed: () => _copyUid(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Foto de Google si existe; si no (o si no carga), la inicial del correo.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.photoUrl, required this.email});

  final String? photoUrl;
  final String email;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final initial = Center(
      child: Text(
        email.isEmpty ? '?' : email[0].toUpperCase(),
        style: theme.textTheme.headlineLarge?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    return Container(
      width: 96,
      height: 96,
      // Aro del color de la tarjeta para separar la foto del encabezado
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.surface),
      child: ClipOval(
        child: ColoredBox(
          color: scheme.primaryContainer,
          child: photoUrl == null
              ? initial
              : Image.network(
                  photoUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => initial,
                ),
        ),
      ),
    );
  }
}

class _VerifiedChip extends StatelessWidget {
  const _VerifiedChip({required this.verified});

  final bool verified;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background =
        verified ? scheme.secondaryContainer : scheme.errorContainer;
    final foreground =
        verified ? scheme.onSecondaryContainer : scheme.onErrorContainer;

    return Chip(
      avatar: Icon(
        verified ? Icons.verified : Icons.error_outline,
        size: 18,
        color: foreground,
      ),
      label: Text(verified ? 'Correo verificado' : 'Sin verificar'),
      labelStyle: TextStyle(color: foreground),
      backgroundColor: background,
      side: BorderSide.none,
    );
  }
}

/// Un renglón del gafete: ícono, etiqueta y valor.
class _BadgeRow extends StatelessWidget {
  const _BadgeRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 22, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium),
                Text(value, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
