import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../services/usuario_service.dart';

class DireccionesScreen extends StatefulWidget {
  const DireccionesScreen({super.key});

  @override
  State<DireccionesScreen> createState() => _DireccionesScreenState();
}

class _DireccionesScreenState extends State<DireccionesScreen> {
  late final Stream<Map<String, dynamic>> _stream = UsuarioService.perfil();

  List<Map<String, dynamic>> _leer(Map<String, dynamic> perfil) {
    final lista = (perfil['direcciones'] as List?) ?? const [];
    return [for (final d in lista) Map<String, dynamic>.from(d as Map)];
  }

  Future<void> _guardar(List<Map<String, dynamic>> nueva) async {
    try {
      await UsuarioService.guardarDirecciones(nueva);
    } catch (e) {
      debugPrint('Error guardando direcciones: $e');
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

  Future<void> _formulario(
    List<Map<String, dynamic>> actuales, {
    int? indice,
  }) async {
    final resultado = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.fondo,
      builder: (_) => _FormularioDireccion(
        inicial: indice == null ? null : actuales[indice],
      ),
    );
    if (resultado == null) return;

    final nueva = [...actuales];
    if (indice == null) {
      nueva.add(resultado);
    } else {
      nueva[indice] = resultado;
    }
    await _guardar(nueva);
  }

  Future<void> _borrar(List<Map<String, dynamic>> actuales, int indice) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.superficie,
        title: const Text('Eliminar dirección'),
        content: const Text('¿Quieres eliminar esta dirección?'),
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
    final nueva = [...actuales]..removeAt(indice);
    await _guardar(nueva);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: _stream,
      builder: (context, snap) {
        final cargando = !snap.hasData && !snap.hasError;
        final lista = snap.hasData
            ? _leer(snap.data!)
            : <Map<String, dynamic>>[];

        return Scaffold(
          appBar: AppBar(title: const Text('Direcciones de envío')),
          floatingActionButton: snap.hasData
              ? FloatingActionButton.extended(
                  onPressed: () => _formulario(lista),
                  backgroundColor: AppColors.naranja,
                  foregroundColor: Colors.black,
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar dirección'),
                )
              : null,
          body: snap.hasError
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No se pudieron cargar tus direcciones.',
                      style: TextStyle(color: AppColors.textoSecundario),
                    ),
                  ),
                )
              : cargando
              ? const Center(child: CircularProgressIndicator())
              : lista.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_off_outlined,
                        size: 56,
                        color: AppColors.textoSecundario,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Aún no tienes direcciones guardadas',
                        style: TextStyle(color: AppColors.textoSecundario),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                  itemCount: lista.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _TarjetaDireccion(
                    direccion: lista[i],
                    onEditar: () => _formulario(lista, indice: i),
                    onBorrar: () => _borrar(lista, i),
                  ),
                ),
        );
      },
    );
  }
}

class _TarjetaDireccion extends StatelessWidget {
  final Map<String, dynamic> direccion;
  final VoidCallback onEditar;
  final VoidCallback onBorrar;
  const _TarjetaDireccion({
    required this.direccion,
    required this.onEditar,
    required this.onBorrar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
      decoration: BoxDecoration(
        color: AppColors.superficie,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.location_on_outlined, color: AppColors.naranja),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${direccion['alias'] ?? 'Dirección'}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${direccion['nombre'] ?? ''}',
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  '${direccion['direccion'] ?? ''}, ${direccion['ciudad'] ?? ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textoSecundario,
                  ),
                ),
                Text(
                  'CP ${direccion['codigoPostal'] ?? ''} · Tel. ${direccion['telefono'] ?? ''}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Editar',
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: onEditar,
          ),
          IconButton(
            tooltip: 'Eliminar',
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: onBorrar,
          ),
        ],
      ),
    );
  }
}

class _FormularioDireccion extends StatefulWidget {
  final Map<String, dynamic>? inicial;
  const _FormularioDireccion({this.inicial});

  @override
  State<_FormularioDireccion> createState() => _FormularioDireccionState();
}

class _FormularioDireccionState extends State<_FormularioDireccion> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _alias;
  late final TextEditingController _nombre;
  late final TextEditingController _direccion;
  late final TextEditingController _ciudad;
  late final TextEditingController _cp;
  late final TextEditingController _telefono;

  @override
  void initState() {
    super.initState();
    final d = widget.inicial ?? const <String, dynamic>{};
    _alias = TextEditingController(text: '${d['alias'] ?? ''}');
    _nombre = TextEditingController(text: '${d['nombre'] ?? ''}');
    _direccion = TextEditingController(text: '${d['direccion'] ?? ''}');
    _ciudad = TextEditingController(text: '${d['ciudad'] ?? ''}');
    _cp = TextEditingController(text: '${d['codigoPostal'] ?? ''}');
    _telefono = TextEditingController(text: '${d['telefono'] ?? ''}');
  }

  @override
  void dispose() {
    _alias.dispose();
    _nombre.dispose();
    _direccion.dispose();
    _ciudad.dispose();
    _cp.dispose();
    _telefono.dispose();
    super.dispose();
  }

  String? _requerido(String? v, String mensaje) =>
      (v == null || v.trim().isEmpty) ? mensaje : null;

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, <String, dynamic>{
      'alias': _alias.text.trim(),
      'nombre': _nombre.text.trim(),
      'direccion': _direccion.text.trim(),
      'ciudad': _ciudad.text.trim(),
      'codigoPostal': _cp.text.trim(),
      'telefono': _telefono.text.trim(),
    });
  }

  Widget _campo(
    TextEditingController controlador,
    String etiqueta, {
    TextInputType? teclado,
    List<TextInputFormatter>? formatos,
    String? Function(String?)? validar,
  }) {
    OutlineInputBorder borde(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controlador,
        keyboardType: teclado,
        inputFormatters: formatos,
        validator: validar,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          labelText: etiqueta,
          labelStyle: const TextStyle(color: AppColors.textoSecundario),
          filled: true,
          fillColor: AppColors.superficie,
          border: borde(Colors.transparent),
          enabledBorder: borde(Colors.transparent),
          focusedBorder: borde(AppColors.naranja),
          errorBorder: borde(Colors.redAccent),
          focusedErrorBorder: borde(Colors.redAccent),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.inicial != null;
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
                editando ? 'Editar dirección' : 'Nueva dirección',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _campo(
                _alias,
                'Nombre de la dirección (Casa, Trabajo…)',
                validar: (v) => _requerido(v, 'Escribe un nombre'),
              ),
              _campo(
                _nombre,
                'Nombre de quien recibe',
                validar: (v) => _requerido(v, 'Ingresa el nombre'),
              ),
              _campo(
                _direccion,
                'Calle y número',
                validar: (v) => _requerido(v, 'Ingresa la dirección'),
              ),
              _campo(
                _ciudad,
                'Ciudad y estado',
                validar: (v) => _requerido(v, 'Ingresa la ciudad'),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _campo(
                      _cp,
                      'Código postal',
                      teclado: TextInputType.number,
                      formatos: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(5),
                      ],
                      validar: (v) =>
                          (v ?? '').length == 5 ? null : 'Debe tener 5 dígitos',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _campo(
                      _telefono,
                      'Teléfono',
                      teclado: TextInputType.phone,
                      formatos: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      validar: (v) => (v ?? '').length == 10
                          ? null
                          : 'Debe tener 10 dígitos',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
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
