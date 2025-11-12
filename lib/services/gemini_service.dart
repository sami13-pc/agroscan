import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../utils/constants.dart';

class GeminiService {
  // 🔹 Modelo actualizado (acepta texto e imágenes)
  final _model = GenerativeModel(
    model: 'gemini-2.0-flash',
    apiKey: geminiApiKey,
    systemInstruction: Content.text(
      'Eres un asistente experto en el diagnóstico de plantas. '
          'Responde con explicaciones claras, breves y útiles. '
          'Si el usuario envía una imagen, analiza hojas, tallos o flores para detectar enfermedades o plagas.',
    ),
  );

  /// 🔹 Analiza una planta a partir de texto y una imagen opcional.
  Future<String> analyzePlant({
    required String question,
    Uint8List? imageBytes,
    String? mimeType,
  }) async {
    try {
      final List<Content> content = [
        if (imageBytes != null && mimeType != null)
          Content.multi([
            TextPart(question),
            DataPart(mimeType, imageBytes),
          ])
        else
          Content.text(question),
      ];

      final response = await _model.generateContent(content);
      return response.text?.trim() ?? 'No se obtuvo respuesta del modelo.';
    } catch (e) {
      return 'Error al analizar la planta: $e';
    }
  }
}
