import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

/// Único punto de la app que habla con Firebase Authentication.
/// Las pantallas llaman a estos métodos y no a FirebaseAuth directamente.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ID del cliente OAuth *Web* de Firebase (client_type 3). Es OPCIONAL:
  // en Android el plugin lo lee solo de google-services.json. Solo si falla,
  // se puede pasar a mano:
  // flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=xxxx.apps.googleusercontent.com
  static const _googleServerClientId =
      String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');

  // google_sign_in 7 exige llamar initialize() una sola vez en toda la app.
  // Es static para que todas las instancias de AuthService compartan el mismo.
  static Future<void>? _googleInit;

  User? get currentUser => _auth.currentUser;

  /// true si la sesión actual se abrió con Google.
  bool get isGoogleUser =>
      _auth.currentUser?.providerData.any((p) => p.providerId == 'google.com') ??
      false;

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

  Future<void> _initGoogle() {
    return _googleInit ??= GoogleSignIn.instance.initialize(
      serverClientId:
          _googleServerClientId.isEmpty ? null : _googleServerClientId,
    );
  }

  /// Inicia sesión con Google. Devuelve true si entró y false si el usuario
  /// canceló. Cualquier otro problema se lanza como excepción.
  Future<bool> signInWithGoogle() async {
    // En web, Firebase abre su propia ventana emergente de Google
    if (kIsWeb) {
      try {
        await _auth.signInWithPopup(GoogleAuthProvider());
        return true;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'popup-closed-by-user' ||
            e.code == 'cancelled-popup-request') {
          return false;
        }
        rethrow;
      }
    }

    // En Android: 1) Google muestra sus cuentas y nos da un idToken,
    // 2) con ese token Firebase crea o abre la cuenta del usuario.
    await _initGoogle();
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      rethrow;
    }

    final credential = GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
    await _auth.signInWithCredential(credential);
    return true;
  }

  Future<void> signOut() async {
    // Si entró con Google en Android, también cerramos la sesión de Google
    // para que la próxima vez pueda elegir otra cuenta.
    if (!kIsWeb && isGoogleUser) {
      try {
        await _initGoogle();
        await GoogleSignIn.instance.signOut();
      } catch (_) {
        // Si esto falla, igual cerramos la sesión de Firebase abajo
      }
    }
    await _auth.signOut();
  }
}
