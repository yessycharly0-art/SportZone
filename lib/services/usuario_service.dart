import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Datos del usuario guardados en Firestore: colección "usuarios",
/// un documento por usuario (el id es su uid de Firebase Authentication).
///
/// Campos: correo, direcciones (lista), metodoPreferido y rol.
/// El campo "rol" NO se modifica desde la app: se cambia a mano en la
/// consola de Firebase (por ejemplo rol = "admin").
class UsuarioService {
  static DocumentReference<Map<String, dynamic>>? get _ref {
    final usuario = FirebaseAuth.instance.currentUser;
    if (usuario == null) return null;
    return FirebaseFirestore.instance.collection('usuarios').doc(usuario.uid);
  }

  /// Datos del perfil en tiempo real (mapa vacío si todavía no existe).
  static Stream<Map<String, dynamic>> perfil() {
    final ref = _ref;
    if (ref == null) return Stream.value(<String, dynamic>{});
    return ref.snapshots().map((doc) => doc.data() ?? <String, dynamic>{});
  }

  static Future<void> _guardar(Map<String, dynamic> datos) async {
    final usuario = FirebaseAuth.instance.currentUser;
    final ref = _ref;
    if (usuario == null || ref == null) {
      throw StateError('No hay una sesión iniciada');
    }
    await ref
        .set({'correo': usuario.email, ...datos}, SetOptions(merge: true))
        .timeout(const Duration(seconds: 10));
  }

  static Future<void> guardarDirecciones(
    List<Map<String, dynamic>> direcciones,
  ) => _guardar({'direcciones': direcciones});

  static Future<void> guardarMetodoPreferido(String metodo) =>
      _guardar({'metodoPreferido': metodo});
}
