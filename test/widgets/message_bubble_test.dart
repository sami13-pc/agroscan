import 'package:books_mobile/widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('mensaje de IA renderiza markdown sin mostrar marcadores crudos',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MessageBubble(
            isUser: false,
            message: '### Titulo\n\n**Paso 1**\n- Regar\n- Ventilar',
          ),
        ),
      ),
    );

    expect(find.text('Titulo'), findsOneWidget);
    expect(find.text('Paso 1'), findsOneWidget);
    expect(find.text('Regar'), findsOneWidget);
    expect(find.text('Ventilar'), findsOneWidget);
    expect(find.textContaining('**Paso 1**'), findsNothing);
  });
}
