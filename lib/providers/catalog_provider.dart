import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

// Se importa con prefijo porque este provider tiene un getter llamado
// "productos" y así no choca con la lista local del mismo nombre.
import '../models/product.dart' as catalogo;

const _categoriasLocalesComplementarias = {
  'Ciclismo',
  'Gimnasio',
  'Yoga',
  'Boxeo',
  'Senderismo',
  'Padel',
  "Jersey's",
  'Accesorios',
  'Deporte Motor',
  'Baseball',
  'Natación',
  'Voleibol',
};

/// Catálogo de productos.
///
/// Empieza con la lista local (para que la app nunca se vea vacía) y, en
/// cuanto Firestore responde, la reemplaza con los productos de la colección
/// "productos", conservando los productos locales de ciclismo, gimnasio, yoga,
/// boxeo, senderismo, pádel, jerseys, accesorios, deporte motor, baseball,
/// natación y voleibol que aún no estén en Firestore. Si Firestore falla o está
/// vacío, se queda con la lista local.
class CatalogProvider extends ChangeNotifier {
  static const String _coleccion = 'productos';

  List<catalogo.Product> _productos = catalogo.productos;
  bool _cargando = true;
  String? _error;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _suscripcion;

  List<catalogo.Product> get productos => _productos;
  bool get cargando => _cargando;
  String? get error => _error;

  /// Empieza a escuchar la colección. Cualquier cambio en Firestore se
  /// refleja solo en la app.
  void escuchar() {
    _suscripcion?.cancel();
    _suscripcion = FirebaseFirestore.instance
        .collection(_coleccion)
        .snapshots()
        .listen(
          (snapshot) {
            final lista = <catalogo.Product>[];
            for (final doc in snapshot.docs) {
              try {
                lista.add(catalogo.Product.fromMap(doc.data(), id: doc.id));
              } catch (e) {
                debugPrint('Producto omitido (${doc.id}): $e');
              }
            }

            if (lista.isNotEmpty) {
              final idsEnFirestore = lista
                  .map((producto) => producto.id)
                  .toSet();
              lista.addAll(
                catalogo.productos.where(
                  (producto) =>
                      _categoriasLocalesComplementarias.contains(
                        producto.categoria,
                      ) &&
                      !idsEnFirestore.contains(producto.id),
                ),
              );
              lista.sort((a, b) => _orden(a).compareTo(_orden(b)));
              _productos = lista;
            }
            _cargando = false;
            _error = null;
            notifyListeners();
          },
          onError: (Object e) {
            debugPrint('Error leyendo Firestore: $e');
            _cargando = false;
            _error = 'No se pudo cargar el catálogo en línea.';
            notifyListeners();
          },
        );
  }

  // Ordena p1, p2, ... p10 por el número y no como texto (p1, p10, p2).
  int _orden(catalogo.Product p) =>
      int.tryParse(p.id.replaceAll(RegExp(r'\D'), '')) ?? 9999;

  /// Sube la lista local a Firestore. Úsalo UNA sola vez para llenar la
  /// base de datos y luego quita la llamada.
  Future<void> subirCatalogoInicial() async {
    final db = FirebaseFirestore.instance;
    final batch = db.batch();
    for (final p in catalogo.productos) {
      batch.set(db.collection(_coleccion).doc(p.id), p.toMap());
    }
    await batch.commit();
    debugPrint(
      'Catálogo inicial subido: ${catalogo.productos.length} productos',
    );
  }

  @override
  void dispose() {
    _suscripcion?.cancel();
    super.dispose();
  }
}
