import 'dart:io';
import 'dart:async';
import 'dart:typed_data';

import 'package:books_mobile/screens/chat_screen.dart';
import 'package:books_mobile/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

void main() {
  late ImagePickerPlatform originalImagePickerPlatform;

  setUp(() {
    originalImagePickerPlatform = ImagePickerPlatform.instance;
  });

  tearDown(() {
    ImagePickerPlatform.instance = originalImagePickerPlatform;
  });

  testWidgets(
    'consulta textual llama createDiagnosis',
    (WidgetTester tester) async {
      final fakeApi = _FakeApiService();

      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(
            apiService: fakeApi,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(find.byType(TextField), 'dime el clima');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump(const Duration(milliseconds: 500));

      expect(fakeApi.diagnosisCalls, 1);
      expect(fakeApi.lastPrompt, 'dime el clima');
      expect(fakeApi.lastImageBytes, isNull);
      expect(find.text('respuesta de analisis'), findsOneWidget);
    },
  );

  testWidgets(
    'saludo se envia al backend y muestra su respuesta',
    (WidgetTester tester) async {
      final fakeApi = _FakeApiService()
        ..diagnosisResponse = {
          'status': 'diagnosed',
          'response':
              'Hola, estoy bien, gracias. Si quieres puedes enviarme una foto de tu planta.',
        };

      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(
            apiService: fakeApi,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(find.byType(TextField), 'hola');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump(const Duration(milliseconds: 500));

      expect(fakeApi.diagnosisCalls, 1);
      expect(fakeApi.lastPrompt, 'hola');
      expect(find.textContaining('puedes enviarme una foto'), findsOneWidget);
    },
  );

  testWidgets(
    'imagen sin texto llama createDiagnosis con imagen',
    (WidgetTester tester) async {
      final fakeApi = _FakeApiService();
      final sampleImageBytes = Uint8List.fromList(<int>[
        137,
        80,
        78,
        71,
        13,
        10,
        26,
        10,
        0,
        0,
        0,
        13,
        73,
        72,
        68,
        82,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        1,
        8,
        6,
        0,
        0,
        0,
        31,
        21,
        196,
        137,
        0,
        0,
        0,
        13,
        73,
        68,
        65,
        84,
        120,
        156,
        99,
        248,
        15,
        4,
        0,
        9,
        251,
        3,
        253,
        167,
        201,
        205,
        163,
        0,
        0,
        0,
        0,
        73,
        69,
        78,
        68,
        174,
        66,
        96,
        130,
      ]);

      ImagePickerPlatform.instance = _FakeImagePickerPlatform(
        bytes: sampleImageBytes,
        path: 'sample.png',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(
            apiService: fakeApi,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byIcon(Icons.add_photo_alternate_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seleccionar de galeria'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(fakeApi.diagnosisCalls, 1);
      expect(fakeApi.lastPrompt, isEmpty);
      expect(fakeApi.lastImageBytes, isNotNull);
      expect(find.text('respuesta de analisis'), findsOneWidget);
    },
    timeout: const Timeout(Duration(seconds: 25)),
  );

  testWidgets(
    'cuando el usuario responde "si", el frontend delega continuidad al backend',
    (WidgetTester tester) async {
      final fakeApi = _FakeApiService()
        ..diagnosisResponse = {
          'status': 'diagnosed',
          'response':
              'Se observan signos de enfermedad fungica con manchas y afectacion media.',
        };
      final sampleImageBytes = Uint8List.fromList(<int>[
        137,
        80,
        78,
        71,
        13,
        10,
        26,
        10,
        0,
        0,
        0,
        13,
        73,
        72,
        68,
        82,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        1,
        8,
        6,
        0,
        0,
        0,
        31,
        21,
        196,
        137,
        0,
        0,
        0,
        13,
        73,
        68,
        65,
        84,
        120,
        156,
        99,
        248,
        15,
        4,
        0,
        9,
        251,
        3,
        253,
        167,
        201,
        205,
        163,
        0,
        0,
        0,
        0,
        73,
        69,
        78,
        68,
        174,
        66,
        96,
        130,
      ]);
      ImagePickerPlatform.instance = _FakeImagePickerPlatform(
        bytes: sampleImageBytes,
        path: 'sample.png',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(
            apiService: fakeApi,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byIcon(Icons.add_photo_alternate_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seleccionar de galeria'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(fakeApi.diagnosisCalls, 1);

      await tester.enterText(find.byType(TextField), 'si');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(fakeApi.diagnosisCalls, 2);
      expect(fakeApi.lastPrompt, 'si');
    },
  );

  testWidgets(
    'si createDiagnosis devuelve timeout no muestra mensaje de error en chat',
    (WidgetTester tester) async {
      final fakeApi = _FakeApiService()
        ..diagnosisResponse = {
          'error': true,
          'status_code': 408,
          'message': 'Timeout al consultar el proveedor IA.',
        };

      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(
            apiService: fakeApi,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(find.byType(TextField), 'consulta');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(fakeApi.diagnosisCalls, 1);
      expect(find.text('consulta'), findsOneWidget);
      expect(find.text('respuesta de analisis'), findsNothing);
      expect(find.textContaining('timeout'), findsNothing);
      expect(find.text('No se pudo analizar la informacion.'), findsNothing);
    },
  );

  testWidgets(
    'si el proveedor responde rechazo generico con imagen, se muestra guia clara',
    (WidgetTester tester) async {
      final fakeApi = _FakeApiService()
        ..diagnosisResponse = {
          'status': 'diagnosed',
          'response': 'No puedo hacer eso con esta imagen.',
        };
      final sampleImageBytes = Uint8List.fromList(<int>[
        137,
        80,
        78,
        71,
        13,
        10,
        26,
        10,
        0,
        0,
        0,
        13,
        73,
        72,
        68,
        82,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        1,
        8,
        6,
        0,
        0,
        0,
        31,
        21,
        196,
        137,
        0,
        0,
        0,
        13,
        73,
        68,
        65,
        84,
        120,
        156,
        99,
        248,
        15,
        4,
        0,
        9,
        251,
        3,
        253,
        167,
        201,
        205,
        163,
        0,
        0,
        0,
        0,
        73,
        69,
        78,
        68,
        174,
        66,
        96,
        130,
      ]);

      ImagePickerPlatform.instance = _FakeImagePickerPlatform(
        bytes: sampleImageBytes,
        path: 'sample.png',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(
            apiService: fakeApi,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byIcon(Icons.add_photo_alternate_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seleccionar de galeria'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(fakeApi.diagnosisCalls, 1);
      expect(find.textContaining('suficiente claridad'), findsOneWidget);
      expect(find.textContaining('No puedo hacer eso'), findsNothing);
    },
  );

  testWidgets(
    'nuevo chat crea una conversacion independiente y no reutiliza el chat anterior',
    (WidgetTester tester) async {
      final fakeApi = _FakeApiService();

      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(
            apiService: fakeApi,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(find.byType(TextField), 'primer mensaje');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(fakeApi.diagnosisCalls, 1);
      expect(fakeApi.lastChatId, 1);
      expect(find.text('primer mensaje'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nuevo Chat'));
      await tester.pumpAndSettle();

      expect(find.text('primer mensaje'), findsNothing);

      await tester.enterText(find.byType(TextField), 'segundo mensaje');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(fakeApi.diagnosisCalls, 2);
      expect(fakeApi.lastChatId, 2);
      expect(find.text('segundo mensaje'), findsOneWidget);
      expect(find.text('primer mensaje'), findsNothing);
    },
  );

  testWidgets(
    'no permite crear nuevo chat mientras la IA responde',
    (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final completer = Completer<Map<String, dynamic>>();
      final fakeApi = _FakeApiService()
        ..diagnosisHandler = ({
          required int chatId,
          String? prompt,
          Object? imageFile,
          Uint8List? imageBytes,
          String? imageName,
          String? source,
        }) {
          return completer.future;
        };

      await tester.pumpWidget(
        MaterialApp(
          home: ChatScreen(
            apiService: fakeApi,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await tester.enterText(find.byType(TextField), 'mensaje en curso');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pump();

      final newChatLabel = find.text('Nuevo Chat', skipOffstage: false);
      expect(newChatLabel, findsOneWidget);

      await tester.tap(newChatLabel);
      await tester.pump();

      expect(find.text('mensaje en curso'), findsWidgets);
      expect(fakeApi.createChatCalls, 1);

      completer.complete({
        'status': 'diagnosed',
        'response': 'respuesta final',
        'provider_used': 'openai',
        'fallback_used': false,
      });

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    },
  );
}

class _FakeApiService extends ApiService {
  int diagnosisCalls = 0;
  int createChatCalls = 0;
  int? lastChatId;
  String? lastPrompt;
  Uint8List? lastImageBytes;
  Future<Map<String, dynamic>> Function({
    required int chatId,
    String? prompt,
    Object? imageFile,
    Uint8List? imageBytes,
    String? imageName,
    String? source,
  })? diagnosisHandler;
  Map<String, dynamic> diagnosisResponse = {
    'status': 'diagnosed',
    'response': 'respuesta de analisis',
    'provider_used': 'openai',
    'fallback_used': false,
  };

  @override
  Future<List<dynamic>> getChats() async => [];

  @override
  Future<List<dynamic>> getMessages(int chatId) async => [];

  @override
  Future<Map<String, dynamic>?> getMe() async => {
        'name': 'Tester',
        'email': 'tester@example.com',
        'onboarding_seen_at': '2026-01-01 10:00:00',
      };

  @override
  Future<Map<String, dynamic>> completeOnboarding() async => {'message': 'ok'};

  @override
  Future<Map<String, dynamic>?> createChat({required String title}) async => {
        'id': ++createChatCalls,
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
    lastChatId = chatId;
    lastPrompt = prompt;
    lastImageBytes = imageBytes;
    if (diagnosisHandler != null) {
      return diagnosisHandler!(
        chatId: chatId,
        prompt: prompt,
        imageFile: imageFile,
        imageBytes: imageBytes,
        imageName: imageName,
        source: source,
      );
    }
    return diagnosisResponse;
  }

  @override
  Future<void> logout() async {}
}

class _FakeImagePickerPlatform extends ImagePickerPlatform {
  _FakeImagePickerPlatform({
    required this.bytes,
    required this.path,
  });

  final Uint8List bytes;
  final String path;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    return XFile.fromData(
      bytes,
      mimeType: 'image/png',
      path: path,
      name: path,
    );
  }
}
