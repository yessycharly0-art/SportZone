import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/formato.dart';
import '../models/sesion.dart';
import '../providers/cart_provider.dart';
import '../services/pedidos_service.dart';

enum MetodoPago { tarjeta, efectivo, transferencia }

/// Pantalla de pago: dirección de envío, método de pago y resumen.
/// El pedido se guarda en Firestore (colección "pedidos"). El pago es
/// simulado: no se guarda ningún dato de la tarjeta.
class PagoScreen extends StatefulWidget {
  const PagoScreen({super.key});

  @override
  State<PagoScreen> createState() => _PagoScreenState();
}

class _PagoScreenState extends State<PagoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _direccion = TextEditingController();
  final _ciudad = TextEditingController();
  final _cp = TextEditingController();
  final _telefono = TextEditingController();
  final _numeroTarjeta = TextEditingController();
  final _vencimiento = TextEditingController();
  final _cvv = TextEditingController();

  MetodoPago _metodo = MetodoPago.tarjeta;
  bool _guardando = false;

  // Se genera una sola vez: si el usuario reintenta, se sobrescribe el mismo
  // documento y no se duplica el pedido.
  final String _folio =
      'SZ-${(DateTime.now().millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0')}';

  @override
  void dispose() {
    _nombre.dispose();
    _direccion.dispose();
    _ciudad.dispose();
    _cp.dispose();
    _telefono.dispose();
    _numeroTarjeta.dispose();
    _vencimiento.dispose();
    _cvv.dispose();
    super.dispose();
  }

  String get _nombreMetodo {
    switch (_metodo) {
      case MetodoPago.tarjeta:
        final n = _numeroTarjeta.text.replaceAll(' ', '');
        final fin = n.length >= 4 ? n.substring(n.length - 4) : '';
        return 'Tarjeta terminada en $fin';
      case MetodoPago.efectivo:
        return 'Efectivo al recibir';
      case MetodoPago.transferencia:
        return 'Transferencia bancaria';
    }
  }

  String? _requerido(String? v, String mensaje) =>
      (v == null || v.trim().isEmpty) ? mensaje : null;

  String? _validarVencimiento(String? v) {
    final texto = v ?? '';
    if (!RegExp(r'^(0[1-9]|1[0-2])/\d{2}$').hasMatch(texto)) {
      return 'Usa el formato MM/AA';
    }
    final mes = int.parse(texto.substring(0, 2));
    final anio = 2000 + int.parse(texto.substring(3, 5));
    final ahora = DateTime.now();
    if (anio < ahora.year || (anio == ahora.year && mes < ahora.month)) {
      return 'Tarjeta vencida';
    }
    return null;
  }

  Future<void> _confirmar() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Revisa los campos marcados en rojo')),
      );
      return;
    }

    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final carrito = context.read<CartProvider>();
    final items = carrito.items;
    final subtotal = carrito.subtotal;
    final envio = carrito.envio;
    final total = carrito.total;
    final metodo = _nombreMetodo;
    final direccion = '${_direccion.text.trim()}, ${_ciudad.text.trim()}';

    setState(() => _guardando = true);
    try {
      await PedidosService.guardar(
        folio: _folio,
        correo: Sesion.correo,
        nombre: _nombre.text.trim(),
        direccion: _direccion.text.trim(),
        ciudad: _ciudad.text.trim(),
        codigoPostal: _cp.text.trim(),
        telefono: _telefono.text.trim(),
        metodoPago: _metodo.name,
        items: items,
        subtotal: subtotal,
        envio: envio,
        total: total,
      );
    } catch (e) {
      debugPrint('Error guardando el pedido: $e');
      if (!mounted) return;
      setState(() => _guardando = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo guardar el pedido. Revisa tu conexión e inténtalo '
            'de nuevo.',
          ),
        ),
      );
      return;
    }

    if (!mounted) return;
    setState(() => _guardando = false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.superficie,
        title: const Text('¡Pedido confirmado!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Folio: $_folio'),
            const SizedBox(height: 8),
            Text('Total: ${formatearPrecio(total)}'),
            const SizedBox(height: 8),
            Text('Pago: $metodo'),
            const SizedBox(height: 8),
            Text('Envío a: $direccion'),
            const SizedBox(height: 12),
            const Text(
              'Gracias por tu compra en SportZone.',
              style: TextStyle(color: AppColors.textoSecundario),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              carrito.vaciar();
              Navigator.pop(dialogContext); // cierra el aviso
              nav.pop(); // cierra la pantalla de pago
              nav.pop(); // cierra el carrito
            },
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final carrito = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pago'), leading: const BackButton()),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _Titulo('Dirección de envío'),
            _campo(
              controlador: _nombre,
              etiqueta: 'Nombre completo',
              validar: (v) => _requerido(v, 'Ingresa tu nombre'),
            ),
            _campo(
              controlador: _direccion,
              etiqueta: 'Calle y número',
              validar: (v) => _requerido(v, 'Ingresa tu dirección'),
            ),
            _campo(
              controlador: _ciudad,
              etiqueta: 'Ciudad y estado',
              validar: (v) => _requerido(v, 'Ingresa tu ciudad'),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _campo(
                    controlador: _cp,
                    etiqueta: 'Código postal',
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
                    controlador: _telefono,
                    etiqueta: 'Teléfono',
                    teclado: TextInputType.phone,
                    formatos: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    validar: (v) =>
                        (v ?? '').length == 10 ? null : 'Debe tener 10 dígitos',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const _Titulo('Método de pago'),
            _OpcionMetodo(
              icono: Icons.credit_card,
              titulo: 'Tarjeta de crédito o débito',
              subtitulo: 'Visa, Mastercard',
              seleccionado: _metodo == MetodoPago.tarjeta,
              onTap: () => setState(() => _metodo = MetodoPago.tarjeta),
            ),
            if (_metodo == MetodoPago.tarjeta) ...[
              const SizedBox(height: 2),
              _campo(
                controlador: _numeroTarjeta,
                etiqueta: 'Número de tarjeta',
                teclado: TextInputType.number,
                formatos: [_GruposDeCuatro()],
                validar: (v) => (v ?? '').replaceAll(' ', '').length == 16
                    ? null
                    : 'Ingresa los 16 dígitos',
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _campo(
                      controlador: _vencimiento,
                      etiqueta: 'Vence (MM/AA)',
                      teclado: TextInputType.number,
                      formatos: [_FormatoVencimiento()],
                      validar: _validarVencimiento,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _campo(
                      controlador: _cvv,
                      etiqueta: 'CVV',
                      teclado: TextInputType.number,
                      oculto: true,
                      formatos: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      validar: (v) =>
                          (v ?? '').length >= 3 ? null : 'Mínimo 3 dígitos',
                    ),
                  ),
                ],
              ),
            ],
            _OpcionMetodo(
              icono: Icons.payments_outlined,
              titulo: 'Efectivo al recibir',
              subtitulo: 'Pagas cuando llegue tu pedido',
              seleccionado: _metodo == MetodoPago.efectivo,
              onTap: () => setState(() => _metodo = MetodoPago.efectivo),
            ),
            _OpcionMetodo(
              icono: Icons.account_balance_outlined,
              titulo: 'Transferencia bancaria',
              subtitulo: 'Pagas por transferencia',
              seleccionado: _metodo == MetodoPago.transferencia,
              onTap: () => setState(() => _metodo = MetodoPago.transferencia),
            ),
            const SizedBox(height: 8),
            const _Titulo('Resumen del pedido'),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.superficie,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  for (final item in carrito.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _FilaResumen(
                        etiqueta: '${item.cantidad} × ${item.producto.nombre}',
                        valor: formatearPrecio(item.total),
                      ),
                    ),
                  const Divider(height: 20, color: Colors.white12),
                  _FilaResumen(
                    etiqueta: 'Subtotal',
                    valor: formatearPrecio(carrito.subtotal),
                  ),
                  const SizedBox(height: 8),
                  _FilaResumen(
                    etiqueta: 'Envío',
                    valor: carrito.envio == 0
                        ? 'Gratis'
                        : formatearPrecio(carrito.envio),
                    colorValor: AppColors.naranja,
                  ),
                  const Divider(height: 20, color: Colors.white12),
                  _FilaResumen(
                    etiqueta: 'Total',
                    valor: formatearPrecio(carrito.total),
                    grande: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SafeArea(
          top: false,
          child: ElevatedButton(
            onPressed: (carrito.items.isEmpty || _guardando)
                ? null
                : _confirmar,
            child: _guardando
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text('Confirmar pedido · ${formatearPrecio(carrito.total)}'),
          ),
        ),
      ),
    );
  }

  Widget _campo({
    required TextEditingController controlador,
    required String etiqueta,
    TextInputType? teclado,
    List<TextInputFormatter>? formatos,
    String? Function(String?)? validar,
    bool oculto = false,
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
        obscureText: oculto,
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
}

class _Titulo extends StatelessWidget {
  final String texto;
  const _Titulo(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _OpcionMetodo extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String subtitulo;
  final bool seleccionado;
  final VoidCallback onTap;

  const _OpcionMetodo({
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
            color: seleccionado ? AppColors.naranja : Colors.white10,
            width: 1.5,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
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

class _FilaResumen extends StatelessWidget {
  final String etiqueta;
  final String valor;
  final bool grande;
  final Color? colorValor;

  const _FilaResumen({
    required this.etiqueta,
    required this.valor,
    this.grande = false,
    this.colorValor,
  });

  @override
  Widget build(BuildContext context) {
    final tamano = grande ? 18.0 : 13.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            etiqueta,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: tamano,
              fontWeight: grande ? FontWeight.bold : FontWeight.normal,
              color: grande ? Colors.white : AppColors.textoSecundario,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          valor,
          style: TextStyle(
            fontSize: tamano,
            fontWeight: FontWeight.bold,
            color: grande ? AppColors.naranja : (colorValor ?? Colors.white),
          ),
        ),
      ],
    );
  }
}

/// Agrupa los dígitos de la tarjeta de 4 en 4 (máximo 16 dígitos).
class _GruposDeCuatro extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue anterior,
    TextEditingValue nuevo,
  ) {
    final digitos = nuevo.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (var i = 0; i < digitos.length && i < 16; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digitos[i]);
    }
    final texto = buffer.toString();
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}

/// Convierte 4 dígitos en el formato MM/AA.
class _FormatoVencimiento extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue anterior,
    TextEditingValue nuevo,
  ) {
    final digitos = nuevo.text.replaceAll(RegExp(r'\D'), '');
    final limitado = digitos.length > 4 ? digitos.substring(0, 4) : digitos;
    final texto = limitado.length > 2
        ? '${limitado.substring(0, 2)}/${limitado.substring(2)}'
        : limitado;
    return TextEditingValue(
      text: texto,
      selection: TextSelection.collapsed(offset: texto.length),
    );
  }
}
