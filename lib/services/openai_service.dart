import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'plant_ai_service.dart';
import 'plant_conversation_policy.dart';

class OpenAIService implements PlantAiService {
  static const String _model = 'gpt-4o-mini';
  static const String _endpoint = 'https://api.openai.com/v1/chat/completions';
  static const Duration _defaultTimeout = Duration(seconds: 8);

  OpenAIService({
    http.Client? client,
    Duration timeout = _defaultTimeout,
    String? apiKey,
  })  : _client = client ?? http.Client(),
        _timeout = timeout,
        _apiKey = (apiKey ??
                const String.fromEnvironment(
                  'OPENAI_API_KEY',
                  defaultValue: '',
                ))
            .trim();

  final http.Client _client;
  final Duration _timeout;
  final String _apiKey;

  static const String _analysisInstruction =
      PlantConversationPolicy.diagnosisSystemPrompt;

  @override
  Future<String> analyzePlant({
    required String question,
    Uint8List? imageBytes,
    String? mimeType,
  }) async {
    if (_apiKey.isEmpty) {
      return 'No fue posible conectar con el motor de analisis. Intenta nuevamente en unos minutos.';
    }

    final preparedQuestion = imageBytes != null
        ? PlantConversationPolicy.buildImageDiagnosisPrompt(
            userMessage: question,
          )
        : question;

    final userContent = _buildUserContent(
      question: preparedQuestion,
      imageBytes: imageBytes,
      mimeType: mimeType,
    );

    final payload = {
      'model': _model,
      'messages': [
        {
          'role': 'system',
          'content': [
            {
              'type': 'text',
              'text': _analysisInstruction,
            }
          ],
        },
        {
          'role': 'user',
          'content': userContent,
        },
      ],
      'max_tokens': 700,
    };

    try {
      final res = await _postJson(payload);

      if (res.statusCode != 200) {
        if (res.statusCode == 429) {
          return 'La IA tiene alta demanda en este momento. Intenta nuevamente en unos minutos.';
        }
        return 'No fue posible completar el analisis en este momento.';
      }

      final data = _decodeJson(res.body);
      if (data == null) {
        return 'No se obtuvo respuesta del modelo.';
      }

      final content = _extractContent(data);
      if (content == null || content.isEmpty) {
        return 'No se obtuvo respuesta del modelo.';
      }

      return PlantConversationPolicy.postProcessModelResponse(
        response: content,
        hadImageInput: imageBytes != null,
      );
    } on TimeoutException {
      return 'La respuesta esta tardando mas de lo esperado. Intenta nuevamente.';
    } catch (_) {
      return 'No fue posible analizar la planta en este momento.';
    }
  }

  List<Map<String, dynamic>> _buildUserContent({
    required String question,
    Uint8List? imageBytes,
    String? mimeType,
  }) {
    final List<Map<String, dynamic>> userContent = [
      {
        'type': 'text',
        'text': question,
      },
    ];

    if (imageBytes != null && mimeType != null) {
      final b64 = base64Encode(imageBytes);
      userContent.add({
        'type': 'image_url',
        'image_url': {
          'url': 'data:$mimeType;base64,$b64',
        },
      });
    }

    return userContent;
  }

  Future<http.Response> _postJson(Map<String, dynamic> payload) {
    return _client
        .post(
          Uri.parse(_endpoint),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $_apiKey',
          },
          body: jsonEncode(payload),
        )
        .timeout(_timeout);
  }

  Map<String, dynamic>? _decodeJson(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  String? _extractContent(Map<String, dynamic> data) {
    final choices = data['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      return null;
    }

    final message = choices.first['message'] as Map<String, dynamic>?;
    if (message == null) {
      return null;
    }

    final content = message['content'];
    if (content is String) {
      final text = content.trim();
      return text.isEmpty ? null : text;
    }

    if (content is List) {
      final buffer = StringBuffer();
      for (final part in content) {
        if (part is Map && part['type'] == 'text' && part['text'] is String) {
          buffer.write(part['text']);
        }
      }
      final text = buffer.toString().trim();
      return text.isEmpty ? null : text;
    }

    return null;
  }
}
