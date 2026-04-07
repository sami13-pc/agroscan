import 'package:books_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('La app carga pantalla inicial', (WidgetTester tester) async {
    await tester.pumpWidget(const IAPlantApp());
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(IAPlantApp), findsOneWidget);
  });
}
