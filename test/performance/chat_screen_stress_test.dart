import 'dart:io';
import 'dart:typed_data';

import 'package:books_mobile/screens/chat_screen.dart';
import 'package:books_mobile/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('estres: multiples consultas seguidas en chat',
      (WidgetTester tester) async {
    final fakeApi = _FakeStressApiService();

    await tester.pumpWidget(
      MaterialApp(
        home: ChatScreen(apiService: fakeApi),
      ),
    );
    await tester.pumpAndSettle();

    final sw = Stopwatch()..start();
    for (var i = 0; i < 20; i++) {
      await tester.enterText(find.byType(TextField), 'consulta estres $i');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
    }
    sw.stop();

    expect(fakeApi.diagnosisCalls, 20);
    expect(sw.elapsedMilliseconds, lessThan(12000));
  });
}

class _FakeStressApiService extends ApiService {
  int diagnosisCalls = 0;

  @override
  Future<List<dynamic>> getChats() async => [];

  @override
  Future<List<dynamic>> getMessages(int chatId) async => [];

  @override
  Future<Map<String, dynamic>?> getMe() async => {
        'name': 'Stress',
        'email': 'stress@example.com',
        'onboarding_seen_at': '2026-01-01 10:00:00',
      };

  @override
  Future<Map<String, dynamic>> completeOnboarding() async => {'message': 'ok'};

  @override
  Future<Map<String, dynamic>?> createChat({required String title}) async => {
        'id': 1,
        'title': title,
      };

  @override
  Future<Map<String, dynamic>> createDiagnosis({
    required int chatId,
    String? prompt,
    Object? imageFile,
    Uint8List? imageBytes,
    String? imageName,
    String? source,
  }) async {
    diagnosisCalls += 1;
    return {
      'status': 'diagnosed',
      'response': 'respuesta de analisis',
      'provider_used': 'openai',
      'fallback_used': false,
    };
  }

  @override
  Future<void> logout() async {}
}
