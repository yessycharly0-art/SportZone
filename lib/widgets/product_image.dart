import 'package:flutter/material.dart';

import '../models/product.dart';

/// Muestra la imagen de un producto desde los assets del proyecto.
/// Si el archivo no existe, muestra el ícono de su categoría.
class ProductImage extends StatelessWidget {
  final Product producto;
  final double iconSize;
  final BoxFit fit;
  final double radius;

  const ProductImage({
    super.key,
    required this.producto,
    this.iconSize = 48,
    this.fit = BoxFit.contain,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) {
    final imagen = producto.imagenUrl;
    final Widget image;
    if (imagen != null &&
        (imagen.startsWith('http://') || imagen.startsWith('https://'))) {
      image = Image.network(
        imagen,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => _iconoFallback(),
      );
    } else {
      image = Image.asset(
        imagen ?? 'assets/images/productos/${producto.id}.jpg',
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => _iconoFallback(),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ColoredBox(color: const Color(0xFFEDEEF2), child: image),
    );
  }

  Widget _iconoFallback() => Center(
    child: Icon(producto.icono, size: iconSize, color: Colors.black54),
  );
}
