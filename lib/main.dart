import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sportzone_lib/firebase_options.dart';

import 'core/app_theme.dart';
import 'providers/cart_provider.dart';
import 'screens/splash_screen.dart';
import 'providers/catalog_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // El catálogo ya está en Firestore, así que esta línea ya no se ejecuta.
  // Si algún día necesitas volver a subir la lista local, quita las // y
  // ejecuta la app UNA sola vez; luego vuelve a comentarla.
  // await CatalogProvider().subirCatalogoInicial();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => CatalogProvider()..escuchar()),
      ],
      child: const SportZoneApp(),
    ),
  );
}

class SportZoneApp extends StatelessWidget {
  const SportZoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SportZone',
      debugShowCheckedModeBanner: false,
      theme: buildSportZoneTheme(),
      home: const SplashScreen(),
    );
  }
}
