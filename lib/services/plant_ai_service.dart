import 'dart:typed_data';

abstract class PlantAiService {
  Future<String> analyzePlant({
    required String question,
    Uint8List? imageBytes,
    String? mimeType,
  });
}
