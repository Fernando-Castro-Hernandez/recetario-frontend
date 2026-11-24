import 'package:firebase_auth/firebase_auth.dart';

/// Único punto de la app que habla con Firebase Authentication.
/// Las pantallas llaman a estos métodos y no a FirebaseAuth directamente.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Future<void> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  /// Firebase inicia sesión automáticamente al crear la cuenta.
  /// La cerramos para que el usuario regrese al login, como pide el Hito 1.
  Future<void> signUp(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await _auth.signOut();
  }

  /// El correo de recuperación llega en español.
  Future<void> sendPasswordReset(String email) async {
    await _auth.setLanguageCode('es');
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() => _auth.signOut();
}
