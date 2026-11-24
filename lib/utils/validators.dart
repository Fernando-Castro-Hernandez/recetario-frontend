/// Una regla de contraseña: el texto que ve el usuario y cómo se comprueba.
class PasswordRule {
  final String label;
  final bool Function(String password) isMetBy;

  const PasswordRule(this.label, this.isMetBy);
}

/// Validaciones del registro. El login NO las usa (OWASP: no dar pistas).
class Validators {
  static const String institutionalDomain = '@tecdesoftware.edu.mx';

  static final RegExp _institutionalEmail =
      RegExp(r'^[^\s@]+@tecdesoftware\.edu\.mx$');

  static bool isInstitutionalEmail(String email) {
    return _institutionalEmail.hasMatch(email.trim().toLowerCase());
  }

  static final List<PasswordRule> passwordRules = [
    PasswordRule('Mínimo 8 caracteres', (p) => p.length >= 8),
    PasswordRule('Una letra mayúscula', (p) => RegExp(r'[A-Z]').hasMatch(p)),
    PasswordRule('Una letra minúscula', (p) => RegExp(r'[a-z]').hasMatch(p)),
    PasswordRule('Un número', (p) => RegExp(r'\d').hasMatch(p)),
    PasswordRule('Un símbolo (!@#\$...)', (p) => RegExp(r'[^A-Za-z0-9]').hasMatch(p)),
  ];

  static bool isStrongPassword(String password) {
    return passwordRules.every((rule) => rule.isMetBy(password));
  }
}
