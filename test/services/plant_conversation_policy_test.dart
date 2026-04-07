import 'package:books_mobile/services/plant_conversation_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PlantConversationPolicy', () {
    test('detecta respuestas con posible enfermedad', () {
      expect(
        PlantConversationPolicy.responseSuggestsDisease(
          'Se observan sintomas de infeccion fungica y manchas.',
        ),
        isTrue,
      );
    });

    test('detecta respuestas de planta sana', () {
      expect(
        PlantConversationPolicy.responseSuggestsHealthy(
          'Planta sana, sin signos de enfermedad.',
        ),
        isTrue,
      );
    });

    test('no agrega oferta de plan ni pide segunda imagen por defecto', () {
      final enriched = PlantConversationPolicy.enrichResponseForUx(
        'Se observan manchas foliares y posible hongo.',
      );

      expect(enriched, contains('posible hongo'));
      expect(enriched.toLowerCase(), isNot(contains('segunda imagen')));
      expect(enriched.toLowerCase(), isNot(contains('plan de ayuda')));
    });

    test('no agrega texto extra cuando la planta parece sana', () {
      final enriched = PlantConversationPolicy.enrichResponseForUx(
        'Planta sana, sin signos de enfermedad.',
      );

      expect(enriched, 'Planta sana, sin signos de enfermedad.');
    });

    test('normaliza respuesta de no planta a mensaje util', () {
      final processed = PlantConversationPolicy.postProcessModelResponse(
        response: 'No parece una planta en la imagen.',
        hadImageInput: true,
      );

      expect(processed, contains('no logro ver claramente una planta'));
    });

    test('normaliza rechazo generico en imagen a guia de foto clara', () {
      final processed = PlantConversationPolicy.postProcessModelResponse(
        response: 'No puedo hacer eso con esta imagen.',
        hadImageInput: true,
      );

      expect(processed, contains('suficiente claridad'));
    });

    test('buildQuickReply responde a saludos simples', () {
      expect(PlantConversationPolicy.buildQuickReply('hola'), isNotNull);
      expect(
        PlantConversationPolicy.buildQuickReply('hola tengo manchas en la hoja'),
        isNull,
      );
    });

    test('buildImageDiagnosisPrompt incluye estructura obligatoria', () {
      final prompt = PlantConversationPolicy.buildImageDiagnosisPrompt(
        userMessage: 'Tengo manchas cafes en tomate',
      );
      expect(prompt, contains('1) Que observo:'));
      expect(prompt, contains('2) Como se ve en general'));
      expect(prompt, contains('5) Plan de cuidado:'));
      expect(prompt, contains('Productos o soluciones'));
    });
  });

}
