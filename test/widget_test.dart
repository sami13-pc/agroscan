import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:books_mobile/main.dart';

void main() {
  testWidgets('Carga inicial de la app', (WidgetTester tester) async {
    // Construye la aplicación
    await tester.pumpWidget(const IAPlantApp());

    // Verifica que la pantalla de login se muestre correctamente
    expect(find.text('Iniciar Sesión'), findsOneWidget);
  });
}
