import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Correo de soporte de tu equipo. Escríbelo aquí para que aparezca en la
/// pantalla; si lo dejas vacío, esa sección no se muestra.
const String _correoSoporte = '';

class AyudaScreen extends StatelessWidget {
  const AyudaScreen({super.key});

  static const List<(String, String)> _preguntas = [
    (
      '¿Cómo hago un pedido?',
      'Agrega productos al carrito, abre el carrito y toca "Continuar al '
          'pago". Llena tu dirección de envío, elige el método de pago y '
          'confirma el pedido.',
    ),
    (
      '¿Dónde veo mis pedidos?',
      'En Perfil → Mis pedidos. Ahí aparece cada pedido con su estado '
          '(pendiente, enviado, entregado o cancelado).',
    ),
    (
      '¿Qué métodos de pago puedo usar?',
      'Tarjeta de crédito o débito, efectivo al recibir y transferencia '
          'bancaria.',
    ),
    (
      '¿Guardan los datos de mi tarjeta?',
      'No. Solo se guarda el método de pago que elegiste, nunca el número, '
          'la fecha de vencimiento ni el CVV.',
    ),
    (
      '¿Cómo guardo un producto para después?',
      'Toca el corazón dentro del producto. Lo verás en la pestaña '
          'Favoritos.',
    ),
    (
      '¿Cómo cambio mi dirección de envío?',
      'En Perfil → Direcciones de envío puedes agregar, editar o eliminar '
          'tus direcciones.',
    ),
    (
      '¿Qué son los puntos?',
      'Ganas 1 punto por cada \$10 de tus pedidos. Los puedes ver en tu '
          'perfil.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayuda y soporte')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Preguntas frecuentes',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.superficie,
              borderRadius: BorderRadius.circular(14),
            ),
            clipBehavior: Clip.antiAlias,
            child: Theme(
              data: Theme.of(context)
                  .copyWith(dividerColor: Colors.transparent),
              child: Column(
                children: [
                  for (final (pregunta, respuesta) in _preguntas)
                    ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      title: Text(
                        pregunta,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      children: [
                        Text(
                          respuesta,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: AppColors.textoSecundario,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          if (_correoSoporte.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text(
              '¿Necesitas más ayuda?',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.superficie,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.mail_outline, color: AppColors.naranja),
                  SizedBox(width: 12),
                  Expanded(
                    child: SelectableText(
                      _correoSoporte,
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'SportZone · Proyecto Final\n'
              'Aplicaciones Móviles con Flutter · Equipo 5',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: AppColors.textoSecundario),
            ),
          ),
        ],
      ),
    );
  }
}
