import 'dart:typed_data';

import 'package:google_generative_ai/google_generative_ai.dart';

import 'plant_ai_service.dart';
import 'plant_conversation_policy.dart';

class GeminiService implements PlantAiService {
  GeminiService({String? apiKey})
      : _apiKey = (apiKey ??
                const String.fromEnvironment(
                  'GEMINI_API_KEY',
                  defaultValue: '',
                ))
            .trim();

  final String _apiKey;

  GenerativeModel _buildModel() {
    return GenerativeModel(
      model: 'gemini-1.5-flash-latest',
      apiKey: _apiKey,
      systemInstruction: Content.text(
        PlantConversationPolicy.diagnosisSystemPrompt,
      ),
    );
  }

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

    try {
      final model = _buildModel();
      final List<Content> content = [
        if (imageBytes != null && mimeType != null)
          Content.multi([
            TextPart(preparedQuestion),
            DataPart(mimeType, imageBytes),
          ])
        else
          Content.text(preparedQuestion),
      ];

      final response = await model.generateContent(content);
      final text = response.text?.trim();
      if (text == null || text.isEmpty) {
        return 'No se obtuvo respuesta del modelo.';
      }

      return PlantConversationPolicy.postProcessModelResponse(
        response: text,
        hadImageInput: imageBytes != null,
      );
    } on GenerativeAIException catch (e) {
      final message = e.message.toLowerCase();
      if (message.contains('quota') ||
          message.contains('free_tier') ||
          message.contains('limit')) {
        return 'La IA alcanzo el limite de consultas por ahora. Intenta nuevamente en unos minutos.';
      }
      return 'No fue posible analizar la planta en este momento.';
    } catch (_) {
      return 'No fue posible analizar la planta en este momento.';
    }
  }
}
