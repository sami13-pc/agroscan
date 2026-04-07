import 'dart:io';
import 'dart:typed_data';

import 'package:books_mobile/screens/chat_screen.dart';
import 'package:books_mobile/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('eliminar todo historial borra todos los chats',
      (WidgetTester tester) async {
    final fakeApi = _FakeHistoryApiService();

    await tester.pumpWidget(
      MaterialApp(
        home: ChatScreen(apiService: fakeApi),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Borrar todo'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Eliminar todo'));
    await tester.pumpAndSettle();

    expect(fakeApi.deletedIds.length, 2);
    expect(fakeApi.currentChats, isEmpty);
  });

  testWidgets('despues de borrar todo, nuevo chat arranca limpio',
      (WidgetTester tester) async {
    final fakeApi = _FakeHistoryApiService();

    await tester.pumpWidget(
      MaterialApp(
        home: ChatScreen(apiService: fakeApi),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('prompt anterior'), findsOneWidget);
    expect(find.text('respuesta anterior'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Borrar todo'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Eliminar todo'));
    await tester.pumpAndSettle();

    expect(find.text('prompt anterior'), findsNothing);
    expect(find.text('respuesta anterior'), findsNothing);

    final newChatButton = find.text('Nuevo Chat');
    await tester.ensureVisible(newChatButton);
    await tester.tap(newChatButton);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'nuevo mensaje');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(find.text('nuevo mensaje'), findsOneWidget);
    expect(find.text('prompt anterior'), findsNothing);
    expect(find.text('respuesta anterior'), findsNothing);
  });
}

class _FakeHistoryApiService extends ApiService {
  final List<Map<String, dynamic>> currentChats = <Map<String, dynamic>>[
    {'id': 1, 'title': 'Chat 1'},
    {'id': 2, 'title': 'Chat 2'},
  ];

  final List<int> deletedIds = <int>[];

  @override
  Future<List<dynamic>> getChats() async {
    return List<dynamic>.from(currentChats);
  }

  @override
  Future<List<dynamic>> getMessages(int chatId) async {
    if (chatId == 1) {
      return <dynamic>[
        {
          'prompt': 'prompt anterior',
          'response': 'respuesta anterior',
          'image_url': null,
        }
      ];
    }
    return <dynamic>[];
  }

  @override
  Future<bool> deleteChat(int chatId) async {
    deletedIds.add(chatId);
    currentChats.removeWhere((c) => c['id'] == chatId);
    return true;
  }

  @override
  Future<Map<String, dynamic>?> getMe() async {
    return {
      'name': 'Tester',
      'email': 'tester@example.com',
      'onboarding_seen_at': '2026-01-01 00:00:00',
    };
  }

  @override
  Future<Map<String, dynamic>> completeOnboarding() async {
    return {'message': 'ok'};
  }

  @override
  Future<Map<String, dynamic>?> createChat({required String title}) async {
    return {'id': 99, 'title': title};
  }

  @override
  Future<Map<String, dynamic>> createDiagnosis({
    required int chatId,
    String? prompt,
    Object? imageFile,
    Uint8List? imageBytes,
    String? imageName,
    String? source,
  }) async {
    return {'response': 'ok'};
  }
}
