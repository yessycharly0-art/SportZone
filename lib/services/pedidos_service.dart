import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../providers/cart_provider.dart';

/// Guarda los pedidos en la colección "pedidos" de Firestore.
///
/// IMPORTANTE: nunca se guardan datos de la tarjeta (número, vencimiento
/// ni CVV). Solo se guarda qué método de pago eligió el cliente.
class PedidosService {
  static const String _coleccion = 'pedidos';

  static Future<void> guardar({
    required String folio,
    required String correo,
    required String nombre,
    required String direccion,
    required String ciudad,
    required String codigoPostal,
    required String telefono,
    required String metodoPago,
    required List<CartItem> items,
    required int subtotal,
    required int envio,
    required int total,
  }) {
    final usuario = FirebaseAuth.instance.currentUser;

    return FirebaseFirestore.instance
        .collection(_coleccion)
        .doc(folio)
        .set({
          'folio': folio,
          'uid': usuario?.uid,
          'correo': usuario?.email ?? correo,
          'fecha': FieldValue.serverTimestamp(),
          'estado': 'pendiente',
          'cliente': {
            'nombre': nombre,
            'direccion': direccion,
            'ciudad': ciudad,
            'codigoPostal': codigoPostal,
            'telefono': telefono,
          },
          'metodoPago': metodoPago,
          'productos': [
            for (final item in items)
              {
                'id': item.producto.id,
                'nombre': item.producto.nombre,
                'categoria': item.producto.categoria,
                'precio': item.producto.precio,
                'cantidad': item.cantidad,
                'talla': item.talla,
              },
          ],
          'subtotal': subtotal,
          'envio': envio,
          'total': total,
        })
        .timeout(const Duration(seconds: 10));
  }
}
