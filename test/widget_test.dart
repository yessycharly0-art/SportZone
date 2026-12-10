// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sportzone_lib/main.dart';
import 'package:sportzone_lib/core/app_theme.dart';
import 'package:sportzone_lib/providers/cart_provider.dart';
import 'package:sportzone_lib/providers/catalog_provider.dart';
import 'package:sportzone_lib/screens/main_shell.dart';

void main() {
  testWidgets('muestra la pantalla de inicio', (WidgetTester tester) async {
    await tester.pumpWidget(const SportZoneApp());

    expect(find.text('Tu tienda deportiva'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });

  testWidgets('busca productos sin distinguir acentos desde la pestaña', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProvider(create: (_) => CatalogProvider()),
        ],
        child: MaterialApp(
          theme: buildSportZoneTheme(),
          home: const MainShell(),
        ),
      ),
    );

    await tester.tap(find.text('Búsqueda'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'basquet');
    await tester.pumpAndSettle();

    expect(find.text('Balón Street'), findsOneWidget);
  });
}
