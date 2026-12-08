import 'package:firebase_auth/firebase_auth.dart';

import '../models/sesion.dart';

/// Error con un mensaje ya listo para mostrarle al usuario.
class AuthError implements Exception {
  final String mensaje;
  const AuthError(this.mensaje);

  @override
  String toString() => mensaje;
}

/// Registro, inicio y cierre de sesión con Firebase Authentication
/// (método Correo electrónico/contraseña).
class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Usuario con sesión iniciada, o null si no hay ninguno.
  static User? get usuarioActual => _auth.currentUser;

  static Future<void> registrar(String correo, String contrasena) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: correo,
        password: contrasena,
      );
      Sesion.correo = cred.user?.email ?? correo;
    } on FirebaseAuthException catch (e) {
      throw AuthError(_mensaje(e.code));
    } catch (_) {
      throw const AuthError('No se pudo crear la cuenta. Inténtalo de nuevo.');
    }
  }

  static Future<void> iniciarSesion(String correo, String contrasena) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: correo,
        password: contrasena,
      );
      Sesion.correo = cred.user?.email ?? correo;
    } on FirebaseAuthException catch (e) {
      throw AuthError(_mensaje(e.code));
    } catch (_) {
      throw const AuthError('No se pudo iniciar sesión. Inténtalo de nuevo.');
    }
  }

  static Future<void> recuperarContrasena(String correo) async {
    try {
      await _auth.sendPasswordResetEmail(email: correo);
    } on FirebaseAuthException catch (e) {
      throw AuthError(_mensaje(e.code));
    } catch (_) {
      throw const AuthError('No se pudo enviar el correo. Inténtalo de nuevo.');
    }
  }

  static Future<void> cerrarSesion() async {
    await _auth.signOut();
    Sesion.cerrar();
  }

  static String _mensaje(String codigo) {
    switch (codigo) {
      case 'invalid-email':
        return 'El correo no es válido.';
      case 'user-disabled':
        return 'Esta cuenta está deshabilitada.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'email-already-in-use':
        return 'Ese correo ya está registrado. Inicia sesión.';
      case 'weak-password':
        return 'La contraseña es muy débil (mínimo 6 caracteres).';
      case 'operation-not-allowed':
        return 'El acceso con correo no está activado en Firebase.';
      case 'network-request-failed':
        return 'Sin conexión. Revisa tu internet.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento e inténtalo de nuevo.';
      default:
        return 'No se pudo completar la acción. Inténtalo de nuevo.';
    }
  }
}
