import 'dart:convert';

import 'package:books_mobile/services/openai_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('rendimiento: 200 consultas secuenciales en mock dentro de umbral',
      () async {
    final service = OpenAIService(
      apiKey: 'test-key',
      client: MockClient((_) async => _responseWithContent('ok')),
    );

    final sw = Stopwatch()..start();
    for (var i = 0; i < 200; i++) {
      final result = await service.analyzePlant(question: 'consulta $i');
      expect(result, isNotEmpty);
    }
    sw.stop();

    expect(sw.elapsedMilliseconds, lessThan(3500));
  });

  test('estres: 100 consultas concurrentes sin fallas', () async {
    final service = OpenAIService(
      apiKey: 'test-key',
      client: MockClient((_) async => _responseWithContent('ok')),
    );

    final futures = List<Future<String>>.generate(
      100,
      (i) => service.analyzePlant(question: 'consulta concurrente $i'),
    );

    final sw = Stopwatch()..start();
    final results = await Future.wait(futures);
    sw.stop();

    expect(results.length, 100);
    expect(results.where((r) => r.isEmpty), isEmpty);
    expect(sw.elapsedMilliseconds, lessThan(3500));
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
