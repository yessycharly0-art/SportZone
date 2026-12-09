import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../services/usuario_service.dart';

/// Permite elegir el método de pago preferido.
/// Por seguridad NO se guardan números de tarjeta.
class MetodosPagoScreen extends StatefulWidget {
  const MetodosPagoScreen({super.key});

  @override
  State<MetodosPagoScreen> createState() => _MetodosPagoScreenState();
}

class _MetodosPagoScreenState extends State<MetodosPagoScreen> {
  late final Stream<Map<String, dynamic>> _stream = UsuarioService.perfil();

  Future<void> _elegir(String metodo) async {
    try {
      await UsuarioService.guardarMetodoPreferido(metodo);
    } catch (e) {
      debugPrint('Error guardando método de pago: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo guardar. Revisa tu conexión e inténtalo de nuevo.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Métodos de pago')),
      body: StreamBuilder<Map<String, dynamic>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No se pudo cargar tu método de pago.',
                  style: TextStyle(color: AppColors.textoSecundario),
                ),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final elegido = snap.data!['metodoPreferido'] as String?;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Elige tu método de pago preferido. Por seguridad, SportZone '
                'no guarda números de tarjeta: los datos de la tarjeta se '
                'piden en cada compra.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: AppColors.textoSecundario,
                ),
              ),
              const SizedBox(height: 16),
              _Opcion(
                icono: Icons.credit_card,
                titulo: 'Tarjeta de crédito o débito',
                subtitulo: 'Visa, Mastercard',
                seleccionado: elegido == 'tarjeta',
                onTap: () => _elegir('tarjeta'),
              ),
              _Opcion(
                icono: Icons.payments_outlined,
                titulo: 'Efectivo al recibir',
                subtitulo: 'Pagas cuando llegue tu pedido',
                seleccionado: elegido == 'efectivo',
                onTap: () => _elegir('efectivo'),
              ),
              _Opcion(
                icono: Icons.account_balance_outlined,
                titulo: 'Transferencia bancaria',
                subtitulo: 'Pagas por transferencia',
                seleccionado: elegido == 'transferencia',
                onTap: () => _elegir('transferencia'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Opcion extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String subtitulo;
  final bool seleccionado;
  final VoidCallback onTap;

  const _Opcion({
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.superficie,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: seleccionado ? AppColors.naranja : Colors.black12,
            width: 1.5,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(icono, color: AppColors.naranja),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        subtitulo,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textoSecundario,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  seleccionado
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: seleccionado
                      ? AppColors.naranja
                      : AppColors.textoSecundario,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
