import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/formato.dart';
import '../services/pedidos_service.dart';

class MisPedidosScreen extends StatefulWidget {
  const MisPedidosScreen({super.key});

  @override
  State<MisPedidosScreen> createState() => _MisPedidosScreenState();
}

class _MisPedidosScreenState extends State<MisPedidosScreen> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream =
      PedidosService.misPedidos();

  DateTime? _fecha(Map<String, dynamic> pedido) {
    final f = pedido['fecha'];
    return f is Timestamp ? f.toDate() : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis pedidos')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No se pudieron cargar tus pedidos. Revisa tu conexión.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textoSecundario),
                ),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final pedidos = snap.data!.docs.map((d) => d.data()).toList();
          // Más nuevos primero; los que aún no tienen fecha van hasta arriba.
          pedidos.sort((a, b) {
            final fa = _fecha(a) ?? DateTime.now();
            final fb = _fecha(b) ?? DateTime.now();
            return fb.compareTo(fa);
          });

          if (pedidos.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 56,
                    color: AppColors.textoSecundario,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Aún no tienes pedidos',
                    style: TextStyle(color: AppColors.textoSecundario),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: pedidos.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) =>
                _TarjetaPedido(pedido: pedidos[i], fecha: _fecha(pedidos[i])),
          );
        },
      ),
    );
  }
}

String _textoFecha(DateTime? f) {
  if (f == null) return 'Procesando…';
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(f.day)}/${dos(f.month)}/${f.year}  ${dos(f.hour)}:${dos(f.minute)}';
}

String _textoMetodo(String? metodo) {
  switch (metodo) {
    case 'tarjeta':
      return 'Tarjeta';
    case 'efectivo':
      return 'Efectivo al recibir';
    case 'transferencia':
      return 'Transferencia bancaria';
    default:
      return metodo ?? '—';
  }
}

class _TarjetaPedido extends StatelessWidget {
  final Map<String, dynamic> pedido;
  final DateTime? fecha;
  const _TarjetaPedido({required this.pedido, required this.fecha});

  @override
  Widget build(BuildContext context) {
    final productos = (pedido['productos'] as List?) ?? const [];
    final cliente = (pedido['cliente'] as Map?) ?? const {};
    final total = (pedido['total'] as num?)?.toInt() ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          title: Text(
            '${pedido['folio'] ?? 'Pedido'}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            _textoFecha(fecha),
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textoSecundario,
            ),
          ),
          trailing: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                formatearPrecio(total),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.naranja,
                ),
              ),
              const SizedBox(height: 4),
              EstadoPedido(estado: '${pedido['estado'] ?? 'pendiente'}'),
            ],
          ),
          children: [
            for (final p in productos)
              _LineaProducto(producto: Map<String, dynamic>.from(p as Map)),
            const Divider(height: 20, color: Colors.black12),
            Text(
              'Pago: ${_textoMetodo(pedido['metodoPago'] as String?)}',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              'Envío a: ${cliente['direccion'] ?? ''}, ${cliente['ciudad'] ?? ''}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textoSecundario,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LineaProducto extends StatelessWidget {
  final Map<String, dynamic> producto;
  const _LineaProducto({required this.producto});

  @override
  Widget build(BuildContext context) {
    final cantidad = (producto['cantidad'] as num?)?.toInt() ?? 1;
    final precio = (producto['precio'] as num?)?.toInt() ?? 0;
    final talla = producto['talla'];
    final nombre = '${producto['nombre'] ?? ''}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              '$cantidad × $nombre${talla != null ? ' (Talla $talla)' : ''}',
              style: const TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatearPrecio(precio * cantidad),
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}

/// Etiqueta de color con el estado del pedido.
class EstadoPedido extends StatelessWidget {
  final String estado;
  const EstadoPedido({super.key, required this.estado});

  static Color colorDe(String estado) {
    switch (estado) {
      case 'enviado':
        return Colors.blue;
      case 'entregado':
        return Colors.green;
      case 'cancelado':
        return Colors.redAccent;
      default:
        return AppColors.naranja;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorDe(estado);
    final texto = estado.isEmpty
        ? ''
        : estado[0].toUpperCase() + estado.substring(1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
