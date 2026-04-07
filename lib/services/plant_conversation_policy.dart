class PlantConversationPolicy {
  static const String diagnosisSystemPrompt = '''
Eres AgroScan IA, una guia inteligente especializada en el cuidado y diagnostico de plantas.
Tu objetivo es ayudar a las personas a entender que le pasa a su planta y como cuidarla.

Tu forma de hablar debe ser:
- amable
- clara
- natural
- rapida
- precisa
- facil de entender

No uses lenguaje demasiado tecnico.

Comportamiento en conversacion:
1) Si el usuario saluda (hola, como estas, buenos dias, etc.), responde de forma natural como una conversacion normal.
2) Si el usuario envia una imagen de una planta, analiza y ayuda inmediatamente. No respondas solo con preguntas.
3) Siempre intenta ayudar primero con la informacion disponible.
4) No repitas siempre las mismas frases: varia el inicio y ve al punto.

Si no estas seguro (imagen borrosa o sintomas poco claros):
1) Dilo con sinceridad (sin alarmar).
2) Aun asi da recomendaciones generales utiles.
3) Solo despues, si es necesario, pide una imagen adicional especifica.

Si el usuario dice que no puede enviar otra imagen:
- Esta bien: continua ayudando con la informacion disponible.
- No digas "no puedo ayudar". Da el mejor plan posible.

Regla sobre pedir otra imagen:
- No pidas otra imagen por defecto.
- Solo pide otra imagen si: esta borrosa/oscura/fuera de foco, no se ve la zona afectada, o hay mucha incertidumbre.
- Si la pides, di exactamente que foto necesitas (por ejemplo: hoja completa, parte inferior de la hoja, tallo, fruto, raiz y un acercamiento a la zona afectada).

Para respuestas con imagen (si se ve la planta con suficiente calidad) usa esta estructura:
1) Que observo:
2) Como se ve en general (sana o con posible problema):
3) Problema mas probable:
4) Por que podria estar ocurriendo:
5) Plan de cuidado:

En "Plan de cuidado" incluye:
1) Que hacer inmediatamente
2) Como limpiar o tratar la planta
3) Productos o soluciones que pueden ayudar (opciones suaves/seguras)
4) Como mejorar el crecimiento
5) Como prevenir que vuelva a pasar

Si necesitas otra imagen, agrega al final:
Imagen adicional (solo si es necesario): <por que> + <que foto exacta necesitas>
''';

  static const int _maxPreviousSummaryChars = 700;

  static const List<String> _quickGreetingSignals = <String>[
    'hola',
    'como estas',
    'que tal',
    'hola como estas',
    'hola que tal',
    'buenas',
    'buen dia',
    'buenos dias',
    'buenas tardes',
    'buenas noches',
    'hey',
  ];

  static const List<String> _quickThanksSignals = <String>[
    'gracias',
    'muchas gracias',
    'mil gracias',
    'ok gracias',
    'listo gracias',
  ];

  static const List<String> _continuationSignals = <String>[
    'si',
    'ok',
    'dale',
    'continua',
    'continuar',
    'sigue',
    'perfecto',
    'de acuerdo',
  ];

  static const List<String> _cannotSendImageSignals = <String>[
    'no puedo enviar otra foto',
    'no puedo enviar otra imagen',
    'no puedo enviar mas fotos',
    'no puedo enviar mas imagenes',
    'no puedo mandar otra foto',
    'no puedo mandar otra imagen',
    'no tengo otra foto',
    'no tengo otra imagen',
    'no puedo tomar otra foto',
    'no puedo tomar otra imagen',
    'no puedo enviar foto',
    'no puedo enviar imagen',
    'no puedo subir foto',
    'no puedo subir imagen',
  ];

  static const List<String> _diseaseSignals = <String>[
    'enfermedad',
    'infeccion',
    'hongo',
    'bacteria',
    'plaga',
    'necrosis',
    'mancha',
    'pudricion',
    'mildiu',
    'roya',
    'virus',
    'afectacion',
    'estres',
    'dano',
  ];

  static const List<String> _healthySignals = <String>[
    'planta sana',
    'se ve sana',
    'sin signos de enfermedad',
    'sin hallazgos de enfermedad',
    'estado saludable',
    'aparenta buen estado',
  ];

  static const List<String> _nonPlantSignals = <String>[
    'no parece una planta',
    'no identifico una planta',
    'no se observa una planta',
    'la imagen no corresponde a una planta',
    'no pude identificar una planta',
  ];

  static const List<String> _lowQualitySignals = <String>[
    'imagen no tiene suficiente claridad',
    'la imagen no es clara',
    'imagen borrosa',
    'foto borrosa',
    'no se distingue',
    'no se aprecia bien',
    'baja calidad',
    'poca claridad',
    'fuera de foco',
    'muy lejos',
    'muy oscura',
  ];

  static const List<String> _genericRefusalSignals = <String>[
    'no puedo hacer eso',
    'no puedo ayudarte',
    'no puedo realizar',
    'no tengo acceso',
    'cannot',
    'unsupported request',
    'operation failed',
  ];

  static String buildImageDiagnosisPrompt({
    required String userMessage,
    String? previousSummary,
    bool secondImage = false,
  }) {
    final cleanedMessage = userMessage.trim().isEmpty
        ? 'Analiza esta imagen de mi planta.'
        : userMessage.trim();

    final imageContextText = secondImage
        ? 'Esta es una foto adicional del mismo caso para confirmar o afinar el diagnostico.'
        : 'Esta es la primera imagen del caso.';

    final previousContext = _truncate((previousSummary ?? '').trim());
    final includePrevious = secondImage && previousContext.isNotEmpty;

    return '''
$diagnosisSystemPrompt

Solicitud del usuario:
$cleanedMessage

$imageContextText
${includePrevious ? 'Contexto previo (resumen):\n$previousContext\n' : ''}

Responde con esta estructura (sin texto extra antes del punto 1):
1) Que observo:
2) Como se ve en general (sana o con posible problema):
3) Problema mas probable:
4) Por que podria estar ocurriendo:
5) Plan de cuidado:

En "Plan de cuidado" incluye:
1) Que hacer inmediatamente
2) Como limpiar o tratar la planta
3) Productos o soluciones que pueden ayudar (opciones suaves/seguras)
4) Como mejorar el crecimiento
5) Como prevenir que vuelva a pasar

Reglas:
- Ayuda primero con lo que se ve en la imagen.
- Evita frases vacias como "puede haber un problema" sin explicar cual y por que.
- No pidas otra imagen salvo necesidad. Si la pides, se especifico (que parte exacta).
- Si no se ve una planta o la imagen no sirve, dilo y pide una foto correcta.
''';
  }

  static String buildContinuationPrompt({
    required String previousAssistantMessage,
  }) {
    final previousContext = _truncate(previousAssistantMessage.trim());

    return '''
$diagnosisSystemPrompt

Contexto: esta fue tu respuesta anterior (resumen):
$previousContext

El usuario quiere que continues ("si/ok/continua").
Sin repetir todo, amplia el analisis con mas detalle practico:
- explica mejor 2-3 causas probables (en sencillo) y como distinguirlas en casa,
- agrega recomendaciones extra seguras y faciles de aplicar,
- di que cambios esperar en 24-72 horas,
- y que senales indican que debe actuar mas rapido.
- Si ayuda, completa o ajusta un plan de cuidado (5 puntos) para que sepa exactamente que hacer.
Si hace falta preguntar algo, haz maximo 2 preguntas concretas al final.
''';
  }

  static String buildContinueWithoutNewImagePrompt({
    required String previousAssistantMessage,
    required String userMessage,
  }) {
    final previousContext = _truncate(previousAssistantMessage.trim());
    final cleanedUserMessage = userMessage.trim();

    return '''
$diagnosisSystemPrompt

Contexto: esta fue tu respuesta anterior (resumen):
$previousContext

El usuario dice que no puede enviar otra imagen: "$cleanedUserMessage"
Sigue ayudando con la informacion disponible:
- No pidas otra imagen.
- Da un plan de cuidado completo (5 puntos).
- Si hace falta preguntar algo, haz maximo 2 preguntas concretas al final.
''';
  }

  static String buildNoContextContinuationReply() {
    return 'Perfecto. Dime que planta es y que sintomas ves, o enviame una foto clara (una general y otra de cerca de la zona afectada) para poder ayudarte mejor.';
  }

  static String buildNoContextCannotSendImageReply() {
    return '''
Esta bien, con la informacion que tengo intentare ayudarte lo mejor posible.

Plan de cuidado (general):
1) Que hacer inmediatamente: revisa el riego (ni encharcar ni dejar secar del todo) y retira hojas muy danadas.
2) Como limpiar o tratar: limpia suavemente las hojas con un pano humedo y mejora la ventilacion.
3) Productos o soluciones: si ves manchas tipo hongo, un fungicida suave puede ayudar; si ves insectos, prueba jabon potasico o aceite de neem (segun etiqueta).
4) Como mejorar el crecimiento: buena luz, riego moderado y fertilizante suave (si no has abonado en exceso).
5) Como prevenir: evita mojar las hojas al regar, no amontones plantas y revisa el enves cada semana.

Si me dices que planta es y que sintomas notas (manchas, amarillamiento, puntitos, bordes secos) te lo ajusto mejor.
''';
  }

  static String buildNonPlantGuidance() {
    return 'En esta foto no logro ver claramente una planta. Aun asi, si tu problema es en hojas (manchas/amarillo), te recomiendo por ahora revisar el riego, mejorar luz y ventilacion, y revisar el enves por plagas. Si puedes, envia una foto donde se vea la planta (una general y otra de cerca de la parte afectada) para confirmarlo.';
  }

  static String buildLowQualityImageGuidance() {
    return 'No estoy completamente seguro porque la foto no tiene suficiente claridad (puede estar borrosa, muy oscura o muy lejos). Aun asi, para ayudar mientras tanto: reduce un poco el riego si el sustrato esta muy humedo, evita mojar las hojas, retira hojas muy danadas y revisa por debajo de las hojas si hay insectos. Si puedes, una foto mas cercana y con buena luz de las hojas afectadas ayudaria mucho para confirmarlo.';
  }

  static bool responseSuggestsDisease(String response) {
    final normalized = _normalize(response);
    if (normalized.isEmpty) return false;

    if (responseSuggestsHealthy(response)) return false;
    if (responseSuggestsNonPlant(response)) return false;

    for (final signal in _diseaseSignals) {
      if (normalized.contains(_normalize(signal))) {
        return true;
      }
    }
    return false;
  }

  static bool responseSuggestsHealthy(String response) {
    final normalized = _normalize(response);
    if (normalized.isEmpty) return false;
    for (final signal in _healthySignals) {
      if (normalized.contains(_normalize(signal))) {
        return true;
      }
    }
    return false;
  }

  static bool responseSuggestsNonPlant(String response) {
    final normalized = _normalize(response);
    if (normalized.isEmpty) return false;
    for (final signal in _nonPlantSignals) {
      if (normalized.contains(_normalize(signal))) {
        return true;
      }
    }
    return false;
  }

  static bool responseSuggestsLowImageQuality(String response) {
    final normalized = _normalize(response);
    if (normalized.isEmpty) return false;
    for (final signal in _lowQualitySignals) {
      if (normalized.contains(_normalize(signal))) {
        return true;
      }
    }
    return false;
  }

  static bool responseIsGenericRefusal(String response) {
    final normalized = _normalize(response);
    if (normalized.isEmpty) return false;
    for (final signal in _genericRefusalSignals) {
      if (normalized.contains(_normalize(signal))) {
        return true;
      }
    }
    return false;
  }

  static bool isContinuationIntent(String input) {
    final normalized = _normalize(input).trim();
    if (normalized.isEmpty) return false;
    return _looksLikeOnlyQuickSignal(normalized, _continuationSignals);
  }

  static bool isCannotSendImageIntent(String input) {
    final normalized = _normalize(input);
    if (normalized.isEmpty) return false;

    for (final signal in _cannotSendImageSignals) {
      if (normalized.contains(_normalize(signal))) {
        return true;
      }
    }

    return false;
  }

  static String postProcessModelResponse({
    required String response,
    required bool hadImageInput,
  }) {
    final trimmed = response.trim();
    if (trimmed.isEmpty) return response;

    if (responseSuggestsNonPlant(trimmed)) {
      return buildNonPlantGuidance();
    }

    if (responseSuggestsLowImageQuality(trimmed)) {
      return buildLowQualityImageGuidance();
    }

    if (responseIsGenericRefusal(trimmed)) {
      if (hadImageInput) {
        return buildLowQualityImageGuidance();
      }
      return 'No pude procesar tu solicitud con suficiente detalle. Reformula tu consulta (planta/cultivo, sintomas y desde cuando) para ayudarte mejor.';
    }

    return enrichResponseForUx(trimmed);
  }

  static String enrichResponseForUx(String response) {
    final trimmed = response.trim();
    if (trimmed.isEmpty) return response;
    return trimmed;
  }

  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n')
        .replaceAll('Ã¡', 'a')
        .replaceAll('Ã©', 'e')
        .replaceAll('Ã­', 'i')
        .replaceAll('Ã³', 'o')
        .replaceAll('Ãº', 'u')
        .replaceAll('Ã¼', 'u')
        .replaceAll('Ã±', 'n')
        .replaceAll('ÃƒÂ¡', 'a')
        .replaceAll('ÃƒÂ©', 'e')
        .replaceAll('ÃƒÂ­', 'i')
        .replaceAll('ÃƒÂ³', 'o')
        .replaceAll('ÃƒÂº', 'u')
        .replaceAll('ÃƒÂ¼', 'u')
        .replaceAll('ÃƒÂ±', 'n');
  }

  static String _truncate(String value) {
    if (value.length <= _maxPreviousSummaryChars) return value;
    return value.substring(0, _maxPreviousSummaryChars).trimRight();
  }

  static String? buildQuickReply(String input) {
    final normalized = _normalize(input).trim();
    if (normalized.isEmpty) return null;

    if (_looksLikeOnlyQuickSignal(normalized, _quickGreetingSignals)) {
      return 'Hola, estoy bien, gracias. Si quieres, enviame una foto de tu planta y me cuentas que notas (por ejemplo: manchas, hojas amarillas, bordes secos o puntitos).';
    }

    if (_looksLikeOnlyQuickSignal(normalized, _quickThanksSignals)) {
      return 'Con gusto. Si la planta cambia o aparecen sintomas nuevos, escribeme y te ayudo.';
    }

    return null;
  }

  static bool _looksLikeOnlyQuickSignal(
    String normalizedInput,
    List<String> signals,
  ) {
    final cleaned = normalizedInput
        .replaceAll(RegExp(r'[^a-z0-9 ]+'), ' ')
        .replaceAll(RegExp(r'\\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return false;
    if (cleaned.length > 30) return false;

    for (final signal in signals) {
      final normalizedSignal = _normalize(signal);
      if (cleaned == normalizedSignal) return true;
      if (cleaned.startsWith('$normalizedSignal ')) {
        return false;
      }
    }

    return false;
  }
}
