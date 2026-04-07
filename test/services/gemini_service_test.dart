import 'package:books_mobile/services/gemini_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GeminiService.analyzePlant', () {
    test('retorna mensaje amigable cuando falta GEMINI_API_KEY', () async {
      final service = GeminiService(apiKey: '');

      final result = await service.analyzePlant(
        question: 'Consulta',
      );

      expect(
        result,
        'No fue posible conectar con el motor de analisis. Intenta nuevamente en unos minutos.',
      );
    });
  });
}
