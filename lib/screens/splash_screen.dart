import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/sesion.dart';
import '../widgets/sportzone_logo.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _decidirDestino();
  }

  /// Espera 2 segundos (para que se vea el logo) y revisa si Firebase
  /// recuerda a un usuario: si lo hay entra directo a la app, si no va al
  /// onboarding.
  Future<void> _decidirDestino() async {
    final espera = Future.delayed(const Duration(seconds: 2));

    User? usuario;
    try {
      // authStateChanges() emite una vez Firebase termina de restaurar la
      // sesión guardada (en web esto es asíncrono, por eso no se usa
      // currentUser directamente).
      usuario = await FirebaseAuth.instance.authStateChanges().first.timeout(
        const Duration(seconds: 5),
        onTimeout: () => null,
      );
    } catch (e) {
      debugPrint('No se pudo revisar la sesión: $e');
    }

    await espera;
    if (!mounted) return;

    final Widget destino;
    if (usuario != null) {
      Sesion.correo = usuario.email ?? Sesion.correo;
      destino = const MainShell();
    } else {
      destino = const OnboardingScreen();
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => destino),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomPaint(
        painter: _RayasPainter(),
        child: const SizedBox.expand(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SportZoneLogo(),
                SizedBox(height: 6),
                Text(
                  'Tu tienda deportiva',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RayasPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final pintura = Paint()..color = AppColors.naranja;

    final arriba = Path()
      ..moveTo(w * 0.55, 0)
      ..lineTo(w * 0.85, 0)
      ..lineTo(0, h * 0.27)
      ..lineTo(0, h * 0.17)
      ..close();
    final abajo = Path()
      ..moveTo(w * 0.45, h)
      ..lineTo(w * 0.15, h)
      ..lineTo(w, h * 0.73)
      ..lineTo(w, h * 0.83)
      ..close();

    canvas.drawPath(arriba, pintura);
    canvas.drawPath(abajo, pintura);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
