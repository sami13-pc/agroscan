class AuthErrorMapper {
  static const String _loginInvalidMessage =
      'Usuario o contrasena incorrectos.';
  static const String _emailTakenMessage =
      'Ese correo electronico ya esta registrado.';
  static const String _emailNotRegisteredMessage =
      'El correo electronico no esta registrado.';
  static const String _expiredLinkMessage =
      'El enlace de recuperacion ha expirado o es invalido. Solicita uno nuevo.';
  static const String _passwordConfirmationMessage =
      'Debes confirmar correctamente la nueva contrasena.';
  static const String _tooManyAttemptsMessage =
      'Demasiados intentos. Intenta nuevamente mas tarde.';

  static String mapLoginError(
    Map<String, dynamic> response, {
    String fallback = 'No se pudo iniciar sesion.',
  }) {
    final statusCode = _statusCode(response);
    final message = _message(response);

    if (statusCode == 429 ||
        _containsAny(
          message,
          const [
            'too many',
            'demasiados intentos',
          ],
        )) {
      return _tooManyAttemptsMessage;
    }

    if (_containsAny(
      message,
      const [
        'correo no registrado',
        'email no registrado',
        'no encontramos una cuenta',
        'usuario no encontrado',
      ],
    )) {
      return _emailNotRegisteredMessage;
    }

    if (statusCode == 401 ||
        statusCode == 422 ||
        _containsAny(
          message,
          const [
            'credenciales',
            'incorrect',
            'invalid',
            'usuario o contrasena',
            'contrasena incorrecta',
          ],
        )) {
      return _loginInvalidMessage;
    }

    return _sanitize(message, fallback: fallback);
  }

  static bool isTimeoutError(Map<String, dynamic> response) {
    final statusCode = _statusCode(response);
    if (statusCode == 408) {
      return true;
    }

    return _containsAny(
      _message(response),
      const [
        'timeout',
        'time out',
      ],
    );
  }

  static String mapRegisterError(
    Map<String, dynamic> response, {
    String fallback = 'No se pudo completar el registro.',
  }) {
    final message = _message(response);

    if (_containsAny(
      message,
      const [
        'already been taken',
        'ya esta registrado',
        'ya ha sido registrado',
        'ya fue tomado',
      ],
    )) {
      return _emailTakenMessage;
    }

    if (_containsAny(
      message,
      const [
        'at least 6 characters',
        'al menos 6 caracteres',
      ],
    )) {
      return 'La contrasena debe tener al menos 6 caracteres.';
    }

    if (_containsAny(
      message,
      const [
        'valid email',
        'correo electronico valido',
      ],
    )) {
      return 'Ingresa un correo electronico valido.';
    }

    if (_containsAny(
      message,
      const [
        'name field is required',
        'nombre es obligatorio',
      ],
    )) {
      return 'Ingresa tu nombre.';
    }

    return _sanitize(message, fallback: fallback);
  }

  static String mapForgotPasswordError(
    Map<String, dynamic> response, {
    String fallback = 'No se pudo procesar la solicitud.',
  }) {
    final message = _message(response);

    if (_containsAny(
      message,
      const [
        'correo no registrado',
        'email no registrado',
        'no encontramos una cuenta',
        'no se encuentra registrado',
      ],
    )) {
      return _emailNotRegisteredMessage;
    }

    return _sanitize(message, fallback: fallback);
  }

  static String mapResetPasswordError(
    Map<String, dynamic> response, {
    String fallback = 'No se pudo restablecer la contrasena.',
  }) {
    final message = _message(response);

    if (_containsAny(
      message,
      const [
        'superaste el limite de intentos',
        'demasiados intentos',
        'limite de intentos',
      ],
    )) {
      return _sanitize(
        message,
        fallback: 'Demasiados intentos. Solicita un nuevo codigo.',
      );
    }

    if (_containsAny(
      message,
      const [
        'no coinciden',
        'confirm',
      ],
    )) {
      return _passwordConfirmationMessage;
    }

    if (_containsAny(
      message,
      const [
        'expir',
        'invalido',
        'invalid',
        'token',
        'codigo',
      ],
    )) {
      return _expiredLinkMessage;
    }

    return _sanitize(message, fallback: fallback);
  }

  static int? _statusCode(Map<String, dynamic> response) {
    final dynamic raw =
        response['status_code'] ?? response['status'] ?? response['code'];
    if (raw is int) return raw;
    if (raw is String) return int.tryParse(raw);
    return null;
  }

  static String? _message(Map<String, dynamic> response) {
    final dynamic raw = response['message'];
    if (raw == null) return null;
    final message = raw.toString().trim();
    if (message.isEmpty) return null;
    return message;
  }

  static bool _containsAny(String? source, List<String> needles) {
    if (source == null || source.isEmpty) return false;
    final normalizedSource = _normalize(source);
    for (final needle in needles) {
      if (normalizedSource.contains(_normalize(needle))) {
        return true;
      }
    }
    return false;
  }

  static String _sanitize(String? message, {required String fallback}) {
    final text = message?.trim() ?? '';
    if (text.isEmpty) return fallback;

    const technicalSignals = <String>[
      'stack trace',
      'sqlstate',
      'internal server error',
      'null pointer',
      'exception',
      'fatal error',
      'undefined',
      'line ',
    ];

    final normalized = _normalize(text);
    for (final signal in technicalSignals) {
      if (normalized.contains(_normalize(signal))) {
        return fallback;
      }
    }

    return text;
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
        .replaceAll('ñ', 'n');
  }
}
