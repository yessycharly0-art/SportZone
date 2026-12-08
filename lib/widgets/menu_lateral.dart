import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../screens/cart_screen.dart';
import '../screens/categorias_screen.dart';
import '../screens/favoritos_screen.dart';
import '../screens/profile_screen.dart';
import 'sportzone_logo.dart';

/// Menú lateral (Drawer) que se abre con el botón de las tres barras.
class MenuLateral extends StatelessWidget {
  const MenuLateral({super.key});

  /// Cierra el menú y, si se indica, abre otra pantalla encima.
  void _ir(BuildContext context, Widget? pantalla) {
    final nav = Navigator.of(context);
    nav.pop(); // cierra el menú
    if (pantalla != null) {
      nav.push(MaterialPageRoute(builder: (_) => pantalla));
    }
  }

  void _acercaDe(BuildContext context) {
    final nav = Navigator.of(context);
    nav.pop(); // cierra el menú
    showDialog(
      context: nav.context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.superficie,
        title: const Text('Acerca de SportZone'),
        content: const Text(
          'Aplicación móvil de compra de artículos deportivos hecha con '
          'Flutter.\n\n'
          'Proyecto Final · Aplicaciones Móviles con Flutter\n'
          '9.º Cuatrimestre · Grupo A · Equipo 5',
          style: TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.fondo,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              decoration: const BoxDecoration(
                color: AppColors.superficie,
                border: Border(bottom: BorderSide(color: Colors.white10)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SportZoneLogo(pequeno: true),
                  SizedBox(height: 6),
                  Text(
                    'Tu tienda deportiva',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _Opcion(
              icono: Icons.home_outlined,
              texto: 'Inicio',
              onTap: () => _ir(context, null),
            ),
            _Opcion(
              icono: Icons.grid_view_outlined,
              texto: 'Categorías',
              onTap: () => _ir(context, const CategoriasScreen()),
            ),
            _Opcion(
              icono: Icons.favorite_border,
              texto: 'Favoritos',
              onTap: () => _ir(context, const FavoritosScreen()),
            ),
            _Opcion(
              icono: Icons.shopping_cart_outlined,
              texto: 'Mi carrito',
              onTap: () => _ir(context, const CartScreen()),
            ),
            _Opcion(
              icono: Icons.person_outline,
              texto: 'Mi perfil',
              onTap: () => _ir(context, const ProfileScreen()),
            ),
            const Divider(color: Colors.white10, height: 24),
            _Opcion(
              icono: Icons.info_outline,
              texto: 'Acerca de SportZone',
              onTap: () => _acercaDe(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _Opcion extends StatelessWidget {
  final IconData icono;
  final String texto;
  final VoidCallback onTap;

  const _Opcion({
    required this.icono,
    required this.texto,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icono, color: AppColors.naranja),
      title: Text(texto, style: const TextStyle(fontSize: 14)),
      onTap: onTap,
    );
  }
}
