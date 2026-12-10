import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../core/formato.dart';
import '../models/product.dart' show Product, categorias;
import '../services/pedidos_service.dart';
import '../services/usuario_service.dart';
import '../widgets/product_image.dart';
import 'mis_pedidos_screen.dart' show EstadoPedido;

const List<String> _estados = [
  'pendiente',
  'enviado',
  'entregado',
  'cancelado',
];

String _capitalizar(String t) =>
    t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);

String _fechaTexto(dynamic f) {
  if (f is! Timestamp) return 'Procesando…';
  final d = f.toDate();
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(d.day)}/${dos(d.month)}/${d.year}  ${dos(d.hour)}:${dos(d.minute)}';
}

String _textoMetodo(dynamic metodo) {
  switch (metodo) {
    case 'tarjeta':
      return 'Tarjeta';
    case 'efectivo':
      return 'Efectivo al recibir';
    case 'transferencia':
      return 'Transferencia bancaria';
    default:
      return '${metodo ?? '—'}';
  }
}

/// Panel de administrador: pedidos y productos.
/// Solo se abre si el documento usuarios/{uid} tiene rol = "admin".
/// La seguridad real la dan las reglas de Firestore.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late final Stream<Map<String, dynamic>> _perfil = UsuarioService.perfil();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: _perfil,
      builder: (context, snap) {
        if (snap.hasError || (snap.hasData && snap.data!['rol'] != 'admin')) {
          return Scaffold(
            appBar: AppBar(title: const Text('Administrador')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No tienes acceso a esta sección.',
                  style: TextStyle(color: AppColors.textoSecundario),
                ),
              ),
            ),
          );
        }
        if (!snap.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Panel de administrador'),
              bottom: const TabBar(
                labelColor: AppColors.naranja,
                unselectedLabelColor: AppColors.textoSecundario,
                indicatorColor: AppColors.naranja,
                tabs: [
                  Tab(text: 'Pedidos'),
                  Tab(text: 'Productos'),
                ],
              ),
            ),
            body: const TabBarView(
              children: [_PestanaPedidos(), _PestanaProductos()],
            ),
          ),
        );
      },
    );
  }
}

// ───────────────────────── PEDIDOS ─────────────────────────

class _PestanaPedidos extends StatefulWidget {
  const _PestanaPedidos();

  @override
  State<_PestanaPedidos> createState() => _PestanaPedidosState();
}

class _PestanaPedidosState extends State<_PestanaPedidos> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream =
      PedidosService.todos();
  String _filtro = 'todos';

  void _abrirDetalle(Map<String, dynamic> pedido) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.fondo,
      builder: (_) => _DetallePedido(pedido: pedido),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No se pudieron cargar los pedidos.\n'
                'Revisa que tu usuario tenga rol admin y las reglas de Firestore.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textoSecundario),
              ),
            ),
          );
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final todos = [
          for (final d in snap.data!.docs)
            {...d.data(), 'folio': d.data()['folio'] ?? d.id},
        ];
        var ventas = 0;
        for (final p in todos) {
          if (p['estado'] != 'cancelado') {
            ventas += (p['total'] as num?)?.toInt() ?? 0;
          }
        }
        final visibles = _filtro == 'todos'
            ? todos
            : todos.where((p) => p['estado'] == _filtro).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: _Resumen(
                      valor: '${todos.length}',
                      etiqueta: 'Pedidos',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Resumen(
                      valor: formatearPrecio(ventas),
                      etiqueta: 'Ventas (sin cancelados)',
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                children: [
                  for (final f in ['todos', ..._estados])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(_capitalizar(f)),
                        selected: _filtro == f,
                        showCheckmark: false,
                        selectedColor: AppColors.naranja,
                        backgroundColor: AppColors.superficie,
                        side: BorderSide.none,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _filtro == f ? Colors.black : null,
                        ),
                        onSelected: (_) => setState(() => _filtro = f),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: visibles.isEmpty
                  ? const Center(
                      child: Text(
                        'No hay pedidos en esta categoría',
                        style: TextStyle(color: AppColors.textoSecundario),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      itemCount: visibles.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) => _TarjetaPedidoAdmin(
                        pedido: visibles[i],
                        onTap: () => _abrirDetalle(visibles[i]),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _Resumen extends StatelessWidget {
  final String valor;
  final String etiqueta;
  const _Resumen({required this.valor, required this.etiqueta});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            valor,
            style: const TextStyle(
              fontSize: 17,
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

class _TarjetaPedidoAdmin extends StatelessWidget {
  final Map<String, dynamic> pedido;
  final VoidCallback onTap;
  const _TarjetaPedidoAdmin({required this.pedido, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final total = (pedido['total'] as num?)?.toInt() ?? 0;
    return Material(
      color: AppColors.superficie,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${pedido['folio']}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${pedido['correo'] ?? ''}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textoSecundario,
                      ),
                    ),
                    Text(
                      _fechaTexto(pedido['fecha']),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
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
            ],
          ),
        ),
      ),
    );
  }
}

class _DetallePedido extends StatefulWidget {
  final Map<String, dynamic> pedido;
  const _DetallePedido({required this.pedido});

  @override
  State<_DetallePedido> createState() => _DetallePedidoState();
}

class _DetallePedidoState extends State<_DetallePedido> {
  bool _guardando = false;

  Future<void> _cambiar(String estado) async {
    final folio = '${widget.pedido['folio']}';
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);

    setState(() => _guardando = true);
    try {
      await PedidosService.cambiarEstado(folio, estado);
    } catch (e) {
      debugPrint('Error cambiando estado: $e');
      if (!mounted) return;
      setState(() => _guardando = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo cambiar el estado.')),
      );
      return;
    }
    nav.pop();
    messenger.showSnackBar(
      SnackBar(content: Text('Pedido $folio: ${_capitalizar(estado)}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pedido;
    final cliente = (p['cliente'] as Map?) ?? const {};
    final productos = (p['productos'] as List?) ?? const [];
    final total = (p['total'] as num?)?.toInt() ?? 0;
    final actual = '${p['estado'] ?? 'pendiente'}';

    Widget dato(String etiqueta, String valor) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$etiqueta: ',
              style: const TextStyle(color: AppColors.textoSecundario),
            ),
            TextSpan(text: valor),
          ],
        ),
        style: const TextStyle(fontSize: 12),
      ),
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${p['folio']}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                EstadoPedido(estado: actual),
              ],
            ),
            const SizedBox(height: 12),
            dato('Fecha', _fechaTexto(p['fecha'])),
            dato('Correo', '${p['correo'] ?? ''}'),
            dato('Cliente', '${cliente['nombre'] ?? ''}'),
            dato('Teléfono', '${cliente['telefono'] ?? ''}'),
            dato(
              'Dirección',
              '${cliente['direccion'] ?? ''}, ${cliente['ciudad'] ?? ''}, '
                  'CP ${cliente['codigoPostal'] ?? ''}',
            ),
            dato('Pago', _textoMetodo(p['metodoPago'])),
            const Divider(height: 24),
            for (final item in productos)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${(item as Map)['cantidad'] ?? 1} × ${item['nombre'] ?? ''}'
                  '${item['talla'] != null ? ' (Talla ${item['talla']})' : ''}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            const SizedBox(height: 6),
            Text(
              'Total: ${formatearPrecio(total)}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.naranja,
              ),
            ),
            const Divider(height: 24),
            const Text(
              'Cambiar estado',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final e in _estados)
                  ChoiceChip(
                    label: Text(_capitalizar(e)),
                    selected: actual == e,
                    showCheckmark: false,
                    selectedColor: EstadoPedido.colorDe(e)
                        .withValues(alpha: 0.3),
                    onSelected: _guardando || actual == e
                        ? null
                        : (_) => _cambiar(e),
                  ),
              ],
            ),
            if (_guardando)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: LinearProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── PRODUCTOS ─────────────────────────

class _PestanaProductos extends StatefulWidget {
  const _PestanaProductos();

  @override
  State<_PestanaProductos> createState() => _PestanaProductosState();
}

class _PestanaProductosState extends State<_PestanaProductos> {
  final CollectionReference<Map<String, dynamic>> _coleccion = FirebaseFirestore
      .instance
      .collection('productos');
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream = _coleccion
      .snapshots();

  int _numero(String id) => int.tryParse(id.replaceAll(RegExp(r'\D'), '')) ?? 0;

  String _siguienteId(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    var max = 0;
    for (final d in docs) {
      final n = _numero(d.id);
      if (n > max) max = n;
    }
    return 'p${max + 1}';
  }

  Product? _producto(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    try {
      return Product.fromMap(d.data(), id: d.id);
    } catch (_) {
      return null;
    }
  }

  void _aviso(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _formulario(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs, {
    QueryDocumentSnapshot<Map<String, dynamic>>? editar,
  }) async {
    final resultado = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.fondo,
      builder: (_) => _FormularioProducto(inicial: editar?.data()),
    );
    if (resultado == null) return;

    try {
      if (editar == null) {
        final id = _siguienteId(docs);
        await _coleccion
            .doc(id)
            .set({...resultado, 'rating': 0.0, 'resenas': 0, 'imagenUrl': null})
            .timeout(const Duration(seconds: 10));
        _aviso('Producto agregado ($id)');
      } else {
        await _coleccion
            .doc(editar.id)
            .update(resultado)
            .timeout(const Duration(seconds: 10));
        _aviso('Producto actualizado');
      }
    } catch (e) {
      debugPrint('Error guardando producto: $e');
      _aviso('No se pudo guardar el producto.');
    }
  }

  Future<void> _borrar(QueryDocumentSnapshot<Map<String, dynamic>> doc) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.superficie,
        title: const Text('Eliminar producto'),
        content: Text('¿Eliminar "${doc.data()['nombre'] ?? doc.id}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    try {
      await _coleccion
          .doc(doc.id)
          .delete()
          .timeout(const Duration(seconds: 10));
      _aviso('Producto eliminado');
    } catch (e) {
      debugPrint('Error eliminando producto: $e');
      _aviso('No se pudo eliminar el producto.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No se pudieron cargar los productos.',
                style: TextStyle(color: AppColors.textoSecundario),
              ),
            ),
          );
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = [...snap.data!.docs]
          ..sort((a, b) => _numero(a.id).compareTo(_numero(b.id)));

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _formulario(docs),
            backgroundColor: AppColors.naranja,
            foregroundColor: Colors.black,
            icon: const Icon(Icons.add),
            label: const Text('Agregar producto'),
          ),
          body: docs.isEmpty
              ? const Center(
                  child: Text(
                    'No hay productos',
                    style: TextStyle(color: AppColors.textoSecundario),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                  itemCount: docs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final d = docs[i];
                    final datos = d.data();
                    final producto = _producto(d);
                    final precio = (datos['precio'] as num?)?.toInt() ?? 0;
                    return Container(
                      padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
                      decoration: BoxDecoration(
                        color: AppColors.superficie,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 56,
                            height: 56,
                            child: producto == null
                                ? const Icon(Icons.inventory_2_outlined)
                                : ProductImage(
                                    producto: producto,
                                    iconSize: 24,
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${datos['nombre'] ?? d.id}',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${d.id} · ${datos['categoria'] ?? ''} · ${formatearPrecio(precio)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textoSecundario,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Editar',
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () => _formulario(docs, editar: d),
                          ),
                          IconButton(
                            tooltip: 'Eliminar',
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: () => _borrar(d),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _FormularioProducto extends StatefulWidget {
  final Map<String, dynamic>? inicial;
  const _FormularioProducto({this.inicial});

  @override
  State<_FormularioProducto> createState() => _FormularioProductoState();
}

class _FormularioProductoState extends State<_FormularioProducto> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _precio;
  late final TextEditingController _descripcion;
  late final TextEditingController _tallas;
  String? _categoria;

  @override
  void initState() {
    super.initState();
    final d = widget.inicial ?? const <String, dynamic>{};
    _nombre = TextEditingController(text: '${d['nombre'] ?? ''}');
    _precio = TextEditingController(
      text: d['precio'] == null ? '' : '${(d['precio'] as num).toInt()}',
    );
    _descripcion = TextEditingController(text: '${d['descripcion'] ?? ''}');
    _tallas = TextEditingController(
      text: ((d['tallas'] as List?) ?? const []).join(', '),
    );
    _categoria = d['categoria'] as String?;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    _descripcion.dispose();
    _tallas.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    final tallas = _tallas.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    Navigator.pop(context, <String, dynamic>{
      'nombre': _nombre.text.trim(),
      'categoria': _categoria,
      'precio': int.parse(_precio.text),
      'descripcion': _descripcion.text.trim(),
      'tallas': tallas,
    });
  }

  InputDecoration _decoracion(String etiqueta) {
    OutlineInputBorder borde(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color),
    );
    return InputDecoration(
      labelText: etiqueta,
      labelStyle: const TextStyle(color: AppColors.textoSecundario),
      filled: true,
      fillColor: AppColors.superficie,
      border: borde(Colors.transparent),
      enabledBorder: borde(Colors.transparent),
      focusedBorder: borde(AppColors.naranja),
      errorBorder: borde(Colors.redAccent),
      focusedErrorBorder: borde(Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.inicial != null;
    // Si la categoría guardada no está en la lista, se agrega para que el
    // selector no falle.
    final opciones = <String>{
      ...categorias,
      if (_categoria != null) _categoria!,
    }.toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                editando ? 'Editar producto' : 'Nuevo producto',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombre,
                decoration: _decoracion('Nombre'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Ingresa el nombre'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _categoria,
                decoration: _decoracion('Categoría'),
                items: [
                  for (final c in opciones)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (v) => setState(() => _categoria = v),
                validator: (v) => v == null ? 'Elige una categoría' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _precio,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: _decoracion('Precio (MXN)'),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return (n == null || n <= 0)
                      ? 'Ingresa un precio válido'
                      : null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descripcion,
                maxLines: 3,
                decoration: _decoracion('Descripción'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Ingresa la descripción'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tallas,
                decoration: _decoracion('Tallas separadas por coma (opcional)'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _guardar,
                  child: const Text('Guardar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
