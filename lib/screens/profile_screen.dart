import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/sesion.dart';
import '../providers/cart_provider.dart';
import '../services/auth_service.dart';
import '../services/pedidos_service.dart';
import '../services/usuario_service.dart';
import 'admin_screen.dart';
import 'ayuda_screen.dart';
import 'direcciones_screen.dart';
import 'metodos_pago_screen.dart';
import 'mis_pedidos_screen.dart';
import 'onboarding_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Se crea una sola vez para no volver a suscribirse en cada rebuild.
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _pedidos =
      PedidosService.misPedidos();
  late final Stream<Map<String, dynamic>> _perfil = UsuarioService.perfil();

  void _abrir(Widget pantalla) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla));
  }

  @override
  Widget build(BuildContext context) {
    final favoritos = context.watch<CartProvider>().totalFavoritos;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil'), centerTitle: false),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.superficie,
                border: Border.all(color: AppColors.naranja, width: 2),
              ),
              child: const Icon(
                Icons.person_outline,
                size: 44,
                color: AppColors.naranja,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              Sesion.nombre,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Center(
            child: Text(
              Sesion.correo,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textoSecundario,
              ),
            ),
          ),
          const SizedBox(height: 20),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _pedidos,
            builder: (context, snap) {
              final docs = snap.data?.docs ?? [];
              // 1 punto por cada $10 de compra.
              var puntos = 0;
              for (final d in docs) {
                final total = (d.data()['total'] as num?)?.toInt() ?? 0;
                puntos += total ~/ 10;
              }
              return Row(
                children: [
                  Expanded(
                    child: _Estadistica(
                      valor: '${docs.length}',
                      etiqueta: 'Pedidos',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Estadistica(
                      valor: '$favoritos',
                      etiqueta: 'Favoritos',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Estadistica(valor: '$puntos', etiqueta: 'Puntos'),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: AppColors.superficie,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                _OpcionPerfil(
                  texto: 'Mis pedidos',
                  onTap: () => _abrir(const MisPedidosScreen()),
                ),
                _OpcionPerfil(
                  texto: 'Direcciones de envío',
                  onTap: () => _abrir(const DireccionesScreen()),
                ),
                _OpcionPerfil(
                  texto: 'Métodos de pago',
                  onTap: () => _abrir(const MetodosPagoScreen()),
                ),
                _OpcionPerfil(
                  texto: 'Ayuda y soporte',
                  ultima: true,
                  onTap: () => _abrir(const AyudaScreen()),
                ),
              ],
            ),
          ),
          StreamBuilder<Map<String, dynamic>>(
            stream: _perfil,
            builder: (context, snap) {
              if (snap.data?['rol'] != 'admin') return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.superficie,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.admin_panel_settings_outlined,
                      color: AppColors.naranja,
                    ),
                    title: const Text(
                      'Panel de administrador',
                      style: TextStyle(fontSize: 13),
                    ),
                    trailing: const Icon(Icons.chevron_right, size: 20),
                    onTap: () => _abrir(const AdminScreen()),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () async {
              final cerrarSesion = await showDialog<bool>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  backgroundColor: AppColors.superficie,
                  title: const Text('Cerrar sesión'),
                  content: const Text('¿Quieres salir de tu cuenta?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: const Text('Cerrar sesión'),
                    ),
                  ],
                ),
              );
              if (cerrarSesion != true || !context.mounted) return;
              context.read<CartProvider>().limpiarSesion();
              await AuthService.cerrarSesion();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                (route) => false,
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.naranja,
              side: const BorderSide(color: AppColors.naranja),
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: const Text(
              'Cerrar sesión',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _Estadistica extends StatelessWidget {
  final String valor;
  final String etiqueta;
  const _Estadistica({required this.valor, required this.etiqueta});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            valor,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.naranja,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            etiqueta,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}

class _OpcionPerfil extends StatelessWidget {
  final String texto;
  final bool ultima;
  final VoidCallback onTap;
  const _OpcionPerfil({
    required this.texto,
    required this.onTap,
    this.ultima = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: ListTile(
            dense: true,
            title: Text(texto, style: const TextStyle(fontSize: 13)),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: onTap,
          ),
        ),
        if (!ultima) const Divider(height: 1, color: Colors.black12),
      ],
    );
  }
}
