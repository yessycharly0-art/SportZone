import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../models/product.dart';
import '../providers/catalog_provider.dart';
import '../widgets/product_grid.dart';
import '../widgets/product_image.dart';

String _normalizar(String texto) {
  const con = 'áàäâéèëêíìïîóòöôúùüûñ';
  const sin = 'aaaaeeeeiiiioooouuuun';
  var r = texto.toLowerCase();
  for (var i = 0; i < con.length; i++) {
    r = r.replaceAll(con[i], sin[i]);
  }
  return r;
}

String _textoProductos(int n) => '$n ${n == 1 ? 'producto' : 'productos'}';

/// Pestaña de búsqueda y exploración de categorías.
class BusquedaScreen extends StatefulWidget {
  const BusquedaScreen({super.key});

  @override
  State<BusquedaScreen> createState() => _BusquedaScreenState();
}

class _BusquedaScreenState extends State<BusquedaScreen> {
  final TextEditingController _controlador = TextEditingController();
  String _consulta = '';

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productos = context.watch<CatalogProvider>().productos;
    final consulta = _normalizar(_consulta.trim());

    final resultados = consulta.isEmpty
        ? <Product>[]
        : productos.where((p) {
            return _normalizar(p.nombre).contains(consulta) ||
                _normalizar(p.categoria).contains(consulta) ||
                _normalizar(p.descripcion).contains(consulta);
          }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Búsqueda')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _controlador,
              onChanged: (texto) => setState(() => _consulta = texto),
              decoration: InputDecoration(
                hintText: 'Buscar productos, categorías...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _consulta.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpiar búsqueda',
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () {
                          _controlador.clear();
                          setState(() => _consulta = '');
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: consulta.isEmpty
                ? _CuadriculaCategorias(productos: productos)
                : resultados.isEmpty
                ? const Center(
                    child: Text(
                      'No se encontraron productos',
                      style: TextStyle(color: AppColors.textoSecundario),
                    ),
                  )
                : ProductGrid(lista: resultados),
          ),
        ],
      ),
    );
  }
}

class _CuadriculaCategorias extends StatelessWidget {
  final List<Product> productos;
  const _CuadriculaCategorias({required this.productos});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Text(
            'Explora por categoría',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 280,
              mainAxisExtent: 210,
              crossAxisSpacing: 12,
              mainAxisSpacing: 14,
            ),
            itemCount: categorias.length,
            itemBuilder: (context, i) {
              final categoria = categorias[i];
              final lista = productos
                  .where(
                    (p) => _normalizar(p.categoria) == _normalizar(categoria),
                  )
                  .toList();
              return _TarjetaCategoria(
                categoria: categoria,
                portada: lista.isEmpty ? null : lista.first,
                cantidad: lista.length,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        _CategoriaProductos(categoria: categoria, lista: lista),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TarjetaCategoria extends StatelessWidget {
  final String categoria;
  final Product? portada;
  final int cantidad;
  final VoidCallback onTap;

  const _TarjetaCategoria({
    required this.categoria,
    required this.portada,
    required this.cantidad,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: portada == null
                ? Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.superficie,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      iconoCategoria[categoria] ?? Icons.fitness_center,
                      size: 48,
                      color: AppColors.naranja,
                    ),
                  )
                : ProductImage(
                    producto: portada!,
                    fit: BoxFit.cover,
                    radius: 16,
                    iconSize: 48,
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            categoria,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          Text(
            _textoProductos(cantidad),
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoriaProductos extends StatelessWidget {
  final String categoria;
  final List<Product> lista;
  const _CategoriaProductos({required this.categoria, required this.lista});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$categoria (${lista.length})')),
      body: lista.isEmpty
          ? const Center(
              child: Text(
                'Pronto habrá productos en esta categoría.',
                style: TextStyle(color: AppColors.textoSecundario),
              ),
            )
          : ProductGrid(lista: lista),
    );
  }
}
