import 'dart:async';
import 'dart:convert';

import 'package:books_mobile/services/openai_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('OpenAIService.analyzePlant', () {
    test('retorna mensaje amigable cuando falta OPENAI_API_KEY', () async {
      final service = OpenAIService(
        apiKey: '',
        client: MockClient(
            (_) async => _responseWithContent('No deberia llamar API')),
      );

      final result = await service.analyzePlant(
        question: 'Consulta',
      );

      expect(
        result,
        'No fue posible conectar con el motor de analisis. Intenta nuevamente en unos minutos.',
      );
    });

    test('retorna contenido cuando API responde 200', () async {
      final service = OpenAIService(
        apiKey: 'test-key',
        client: MockClient((_) async => _responseWithContent('Analisis listo')),
      );

      final result = await service.analyzePlant(
        question: 'Hojas amarillas en tomate',
      );

      expect(result, contains('Analisis listo'));
    });

    test('retorna mensaje amigable cuando API responde HTTP != 200', () async {
      final service = OpenAIService(
        apiKey: 'test-key',
        client: MockClient((_) async => http.Response('error backend', 500)),
      );

      final result = await service.analyzePlant(
        question: 'Hojas secas',
      );

      expect(result, 'No fue posible completar el analisis en este momento.');
    });

    test('retorna mensaje de alta demanda en 429', () async {
      final service = OpenAIService(
        apiKey: 'test-key',
        client: MockClient((_) async => http.Response('busy', 429)),
      );

      final result = await service.analyzePlant(
        question: 'Hojas secas',
      );

      expect(
        result,
        'La IA tiene alta demanda en este momento. Intenta nuevamente en unos minutos.',
      );
    });

    test('retorna fallback cuando la respuesta no trae contenido', () async {
      final service = OpenAIService(
        apiKey: 'test-key',
        client: MockClient((_) async => http.Response('{"choices":[]}', 200)),
      );

      final result = await service.analyzePlant(
        question: 'Consulta',
      );

      expect(result, 'No se obtuvo respuesta del modelo.');
    });

    test('retorna timeout amigable cuando falla por tiempo', () async {
      final service = OpenAIService(
        apiKey: 'test-key',
        client: MockClient((_) => throw TimeoutException('timeout')),
      );

      final result = await service.analyzePlant(
        question: 'Consulta',
      );

      expect(
        result,
        'La respuesta esta tardando mas de lo esperado. Intenta nuevamente.',
      );
    });
  });
}

http.Response _responseWithContent(String content) {
  final body = jsonEncode({
    'choices': [
      {
        'message': {
          'content': content,
        }
      }
    ],
  });
  return http.Response(body, 200);
}
