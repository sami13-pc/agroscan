import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../utils/constants.dart';
import 'session_storage.dart';

class ApiService {
  ApiService({
    SessionStorage? sessionStorage,
    String? baseUrlOverride,
  })  : _sessionStorage = sessionStorage ?? const SessionStorage(),
        baseUrl = _resolveBaseUrl(baseUrlOverride ?? apiBaseUrl);

  static const Duration _timeout = Duration(seconds: 8);
  static const Duration _diagnosisTimeout = Duration(seconds: 75);

  final SessionStorage _sessionStorage;
  final String baseUrl;

  static String _resolveBaseUrl(String configuredBaseUrl) {
    final configured = configuredBaseUrl.trim();
    if (configured.isNotEmpty) {
      return _stripTrailingSlash(configured);
    }

    // Local fallback only for non-release development.
    if (!kReleaseMode) {
      if (defaultTargetPlatform == TargetPlatform.android) {
        return 'http://10.0.2.2:8000/api';
      }
      return 'http://127.0.0.1:8000/api';
    }

    return '';
  }

  static String _stripTrailingSlash(String url) {
    if (url.endsWith('/')) {
      return url.substring(0, url.length - 1);
    }
    return url;
  }

  Uri? _endpoint(String path) {
    if (baseUrl.trim().isEmpty) {
      return null;
    }
    return Uri.parse('$baseUrl$path');
  }

  Map<String, String> _authHeaders() {
    return const {
      'Accept': 'application/json',
    };
  }

  String _timeoutMessage(String action) {
    return 'La respuesta esta tardando mas de lo esperado al $action. Intenta nuevamente en unos segundos.';
  }

  String _socketMessage() {
    return 'No logramos conectarnos al servidor. Verifica tu conexion e intenta nuevamente.';
  }

  Map<String, dynamic> _missingBaseUrlPayload() {
    return {
      'error': true,
      'status_code': 503,
      'message':
          'El servicio no esta disponible temporalmente. Intenta nuevamente en unos minutos.',
    };
  }

  String _friendlyServerError({required String fallback}) {
    return fallback.isNotEmpty
        ? fallback
        : 'No fue posible procesar la solicitud en este momento.';
  }

  String _authEndpointErrorMessage({
    required String endpoint,
    required int statusCode,
    required String responseBody,
    required String fallback,
  }) {
    debugPrint('API error at $endpoint (HTTP $statusCode)');
    final sanitizedFallback = _sanitizeUserMessage(
      fallback,
      fallback: _friendlyServerError(
        fallback: 'No fue posible completar la solicitud.',
      ),
    );

    if (statusCode == 404 || statusCode == 405) {
      return sanitizedFallback;
    }

    if (statusCode == 301 ||
        statusCode == 302 ||
        statusCode == 307 ||
        statusCode == 308) {
      return sanitizedFallback;
    }

    if (statusCode >= 500) {
      final serverMessage = _serverMessage(responseBody, '');
      if (serverMessage.trim().isNotEmpty) {
        return _sanitizeUserMessage(
          serverMessage,
          fallback: _friendlyServerError(fallback: sanitizedFallback),
        );
      }
      return _friendlyServerError(fallback: sanitizedFallback);
    }

    return _sanitizeUserMessage(
      _serverMessage(responseBody, sanitizedFallback),
      fallback: sanitizedFallback,
    );
  }

  String _serverMessage(String body, String fallback) {
    final decoded = _decodeBodyMap(body);
    if (decoded == null) return fallback;

    final validation = _validationMessage(decoded);
    if (validation != null && validation.isNotEmpty) return validation;

    if (decoded['message'] is String) {
      return _sanitizeUserMessage(
        decoded['message'].toString(),
        fallback: fallback,
      );
    }
    if (decoded['error'] is String) {
      return _sanitizeUserMessage(
        decoded['error'].toString(),
        fallback: fallback,
      );
    }
    return fallback;
  }

  Map<String, dynamic>? _decodeBodyMap(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {}
    return null;
  }

  String? _validationMessage(Map<String, dynamic> decoded) {
    final errors = decoded['errors'];
    if (errors is! Map) return null;

    for (final value in errors.values) {
      if (value is List && value.isNotEmpty) {
        final first = value.first;
        if (first is String && first.trim().isNotEmpty) {
          return _sanitizeUserMessage(first, fallback: '');
        }
      }

      if (value is String && value.trim().isNotEmpty) {
        return _sanitizeUserMessage(value, fallback: '');
      }
    }
    return null;
  }

  String _sanitizeUserMessage(String message, {required String fallback}) {
    final cleaned = message.trim();
    if (cleaned.isEmpty) return fallback;

    final lowered = cleaned.toLowerCase();
    const technicalSignals = <String>[
      'stack trace',
      'sqlstate',
      'syntax error',
      'internal server error',
      'null pointer',
      'exception',
      'fatal error',
      'undefined index',
      'undefined variable',
      'line ',
      'traceback',
    ];

    for (final signal in technicalSignals) {
      if (lowered.contains(signal)) {
        return fallback;
      }
    }

    return cleaned;
  }

  Map<String, dynamic> _errorPayload({
    required http.Response response,
    required String endpoint,
    required String fallback,
  }) {
    final decoded = _decodeBodyMap(response.body);

    return {
      'error': true,
      'status_code': response.statusCode,
      if (decoded != null) ...decoded,
      'message': _authEndpointErrorMessage(
        endpoint: endpoint,
        statusCode: response.statusCode,
        responseBody: response.body,
        fallback: fallback,
      ),
    };
  }

  Future<Map<String, String>> _headersWithAuth() async {
    final token = await _sessionStorage.readToken();
    return {
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    };
  }

  Future<void> _persistTokenIfPresent(Map<String, dynamic> data) async {
    final token = data['token'];
    if (token is String && token.trim().isNotEmpty) {
      await _sessionStorage.writeToken(token);
    }
  }

  Future<bool> hasSession() {
    return _sessionStorage.hasToken();
  }

  /* ===================== AUTH ===================== */

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final url = _endpoint('/auth/register');
    if (url == null) return _missingBaseUrlPayload();

    try {
      final res = await http.post(
        url,
        headers: _authHeaders(),
        body: {
          'name': name,
          'email': email,
          'password': password,
        },
      ).timeout(_timeout);

      if (res.statusCode == 201) {
        final data = _decodeBodyMap(res.body) ?? <String, dynamic>{};
        await _persistTokenIfPresent(data);
        return data;
      }

      return _errorPayload(
        response: res,
        endpoint: '/auth/register',
        fallback: 'Error al registrar (codigo ${res.statusCode}).',
      );
    } on TimeoutException {
      return {
        'error': true,
        'status_code': 408,
        'message': _timeoutMessage('registrar'),
      };
    } on http.ClientException {
      return {
        'error': true,
        'status_code': 503,
        'message': _socketMessage(),
      };
    } catch (_) {
      return {
        'error': true,
        'status_code': 500,
        'message': 'No fue posible completar el registro en este momento.',
      };
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = _endpoint('/auth/login');
    if (url == null) return _missingBaseUrlPayload();

    try {
      final res = await http.post(
        url,
        headers: _authHeaders(),
        body: {
          'email': email,
          'password': password,
        },
      ).timeout(_timeout);

      if (res.statusCode == 200) {
        final data = _decodeBodyMap(res.body) ?? <String, dynamic>{};
        await _persistTokenIfPresent(data);
        return data;
      }

      return _errorPayload(
        response: res,
        endpoint: '/auth/login',
        fallback: 'Credenciales incorrectas.',
      );
    } on TimeoutException {
      return {
        'error': true,
        'status_code': 408,
        'message': _timeoutMessage('iniciar sesion'),
      };
    } on http.ClientException {
      return {
        'error': true,
        'status_code': 503,
        'message': _socketMessage(),
      };
    } catch (_) {
      return {
        'error': true,
        'status_code': 500,
        'message': 'No fue posible iniciar sesion en este momento.',
      };
    }
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    final url = _endpoint('/auth/forgot-password');
    if (url == null) return _missingBaseUrlPayload();

    try {
      final res = await http.post(
        url,
        headers: _authHeaders(),
        body: {
          'email': email,
        },
      ).timeout(_timeout);

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return _decodeBodyMap(res.body) ??
            {'message': 'Revisa tu correo.', 'cooldown_seconds': 0};
      }

      return _errorPayload(
        response: res,
        endpoint: '/auth/forgot-password',
        fallback: 'No se pudo solicitar recuperacion.',
      );
    } on TimeoutException {
      return {
        'error': true,
        'status_code': 408,
        'message': _timeoutMessage('solicitar recuperacion'),
      };
    } on http.ClientException {
      return {
        'error': true,
        'status_code': 503,
        'message': _socketMessage(),
      };
    } catch (_) {
      return {
        'error': true,
        'status_code': 500,
        'message': 'No fue posible solicitar la recuperacion en este momento.',
      };
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String code,
    required String password,
    required String passwordConfirmation,
  }) async {
    final url = _endpoint('/auth/reset-password');
    if (url == null) return _missingBaseUrlPayload();

    try {
      final res = await http.post(
        url,
        headers: _authHeaders(),
        body: {
          'email': email,
          'code': code,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      ).timeout(_timeout);

      if (res.statusCode == 200) {
        return _decodeBodyMap(res.body) ??
            {'message': 'Contrasena actualizada correctamente.'};
      }

      return _errorPayload(
        response: res,
        endpoint: '/auth/reset-password',
        fallback: 'No se pudo cambiar la contrasena.',
      );
    } on TimeoutException {
      return {
        'error': true,
        'status_code': 408,
        'message': _timeoutMessage('cambiar contrasena'),
      };
    } on http.ClientException {
      return {
        'error': true,
        'status_code': 503,
        'message': _socketMessage(),
      };
    } catch (_) {
      return {
        'error': true,
        'status_code': 500,
        'message': 'No fue posible cambiar la contrasena en este momento.',
      };
    }
  }

  Future<Map<String, dynamic>?> getMe() async {
    final url = _endpoint('/me');
    if (url == null) return null;

    try {
      final res = await http
          .get(url, headers: await _headersWithAuth())
          .timeout(_timeout);
      if (res.statusCode == 200) {
        return _decodeBodyMap(res.body);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> completeOnboarding() async {
    final url = _endpoint('/me/onboarding-complete');
    if (url == null) return _missingBaseUrlPayload();

    try {
      final res = await http
          .post(url, headers: await _headersWithAuth())
          .timeout(_timeout);

      if (res.statusCode == 200) {
        return _decodeBodyMap(res.body) ??
            {'message': 'Instructivo completado.'};
      }

      return {
        'error': true,
        'message': _serverMessage(
          res.body,
          'No se pudo registrar el instructivo.',
        ),
      };
    } on TimeoutException {
      return {
        'error': true,
        'message': _timeoutMessage('guardar instructivo'),
      };
    } on http.ClientException {
      return {
        'error': true,
        'message': _socketMessage(),
      };
    } catch (_) {
      return {
        'error': true,
        'message': 'No fue posible guardar el instructivo en este momento.',
      };
    }
  }

  Future<void> logout() async {
    final token = await _sessionStorage.readToken();
    if (token != null && token.isNotEmpty) {
      final url = _endpoint('/auth/logout');
      if (url != null) {
        try {
          await http
              .post(url, headers: await _headersWithAuth())
              .timeout(_timeout);
        } catch (_) {}
      }
    }

    await _sessionStorage.clearToken();
  }

  /* ===================== CHATS ===================== */

  Future<List<dynamic>> getChats() async {
    final url = _endpoint('/chats');
    if (url == null) return [];

    try {
      final res = await http
          .get(url, headers: await _headersWithAuth())
          .timeout(_timeout);
      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
      debugPrint('Error al cargar chats: ${res.body}');
      return [];
    } catch (e) {
      debugPrint('Error al cargar chats: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> createChat({required String title}) async {
    final url = _endpoint('/chats');
    if (url == null) return null;

    try {
      final res = await http.post(
        url,
        headers: await _headersWithAuth(),
        body: {'title': title},
      ).timeout(_timeout);

      if (res.statusCode == 201 || res.statusCode == 200) {
        return jsonDecode(res.body);
      }
      debugPrint('Error al crear chat: ${res.body}');
      return null;
    } catch (e) {
      debugPrint('Error al crear chat: $e');
      return null;
    }
  }

  Future<bool> deleteChat(int chatId) async {
    final url = _endpoint('/chats/$chatId');
    if (url == null) return false;

    try {
      final res = await http
          .delete(
            url,
            headers: await _headersWithAuth(),
          )
          .timeout(_timeout);

      if (res.statusCode == 200 || res.statusCode == 204) {
        return true;
      }

      debugPrint('Error al eliminar chat: ${res.body}');
      return false;
    } on TimeoutException {
      debugPrint('Error al eliminar chat: timeout de $_timeout');
      return false;
    } on http.ClientException {
      debugPrint('Error al eliminar chat: sin conexion al servidor');
      return false;
    } catch (e) {
      debugPrint('Error al eliminar chat: $e');
      return false;
    }
  }

  Future<List<dynamic>> getMessages(int chatId) async {
    final url = _endpoint('/chats/$chatId/messages');
    if (url == null) return [];

    try {
      final res = await http
          .get(url, headers: await _headersWithAuth())
          .timeout(_timeout);
      if (res.statusCode == 200) {
        return jsonDecode(res.body);
      }
      debugPrint('Error al obtener mensajes: ${res.body}');
      return [];
    } catch (e) {
      debugPrint('Error al obtener mensajes: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> createDiagnosis({
    required int chatId,
    String? prompt,
    Object? imageFile,
    Uint8List? imageBytes,
    String? imageName,
    String? source,
  }) async {
    final uri = _endpoint('/chats/$chatId/diagnoses');
    if (uri == null) return _missingBaseUrlPayload();

    final normalizedPrompt = (prompt ?? '').trim();
    final hasImage = imageBytes != null || imageFile != null;
    if (normalizedPrompt.isEmpty && !hasImage) {
      return {
        'error': true,
        'status_code': 422,
        'message': 'Debes enviar un texto o una imagen.',
      };
    }

    try {
      if (hasImage) {
        final request = http.MultipartRequest('POST', uri);
        request.headers.addAll(await _headersWithAuth());
        if (normalizedPrompt.isNotEmpty) {
          request.fields['prompt'] = normalizedPrompt;
        }
        if ((source ?? '').trim().isNotEmpty) {
          request.fields['source'] = source!.trim();
        }

        if (imageBytes != null) {
          request.files.add(
            http.MultipartFile.fromBytes(
              'image',
              imageBytes,
              filename: imageName ?? 'upload.jpg',
            ),
          );
        } else {
          final imagePath = _imagePath(imageFile);
          if (imagePath != null) {
            request.files
                .add(await http.MultipartFile.fromPath('image', imagePath));
          }
        }

        final streamed = await request.send().timeout(_diagnosisTimeout);
        final res = await http.Response.fromStream(streamed);

        if (res.statusCode == 201 || res.statusCode == 200) {
          return _decodeBodyMap(res.body) ?? <String, dynamic>{};
        }
        return _errorPayload(
          response: res,
          endpoint: '/chats/$chatId/diagnoses',
          fallback: 'No se pudo completar el diagnostico.',
        );
      }

      final res = await http.post(
        uri,
        headers: await _headersWithAuth(),
        body: {'prompt': normalizedPrompt},
      ).timeout(_diagnosisTimeout);

      if (res.statusCode == 201 || res.statusCode == 200) {
        return _decodeBodyMap(res.body) ?? <String, dynamic>{};
      }
      return _errorPayload(
        response: res,
        endpoint: '/chats/$chatId/diagnoses',
        fallback: 'No se pudo completar el diagnostico.',
      );
    } on TimeoutException {
      return {
        'error': true,
        'status_code': 408,
        'message':
            'La respuesta de la IA esta tardando mas de lo esperado. Intenta nuevamente en unos segundos.',
      };
    } on http.ClientException {
      return {
        'error': true,
        'status_code': 503,
        'message': _socketMessage(),
      };
    } catch (_) {
      return {
        'error': true,
        'status_code': 500,
        'message': 'No pudimos procesar el analisis en este momento.',
      };
    }
  }

  // Legacy endpoint kept for compatibility.
  Future<Map<String, dynamic>?> saveMessage({
    required int chatId,
    required String prompt,
    required String response,
    Object? imageFile,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    final uri = _endpoint('/messages');
    if (uri == null) return null;

    try {
      if (imageBytes != null || imageFile != null) {
        final request = http.MultipartRequest('POST', uri);
        request.headers.addAll(await _headersWithAuth());
        request.fields['chat_id'] = chatId.toString();
        request.fields['prompt'] = prompt;
        request.fields['response'] = response;
        if (imageBytes != null) {
          request.files.add(
            http.MultipartFile.fromBytes(
              'image',
              imageBytes,
              filename: imageName ?? 'upload.jpg',
            ),
          );
        } else {
          final imagePath = _imagePath(imageFile);
          if (imagePath != null) {
            request.files
                .add(await http.MultipartFile.fromPath('image', imagePath));
          }
        }

        final streamed = await request.send().timeout(_timeout);
        final res = await http.Response.fromStream(streamed);

        if (res.statusCode == 201) {
          return jsonDecode(res.body);
        }
        debugPrint('Error al guardar mensaje con imagen: ${res.body}');
        return null;
      } else {
        final res = await http.post(
          uri,
          headers: await _headersWithAuth(),
          body: {
            'chat_id': chatId.toString(),
            'prompt': prompt,
            'response': response,
          },
        ).timeout(_timeout);

        if (res.statusCode == 201 || res.statusCode == 200) {
          return jsonDecode(res.body);
        }
        debugPrint('Error al guardar mensaje: ${res.body}');
        return null;
      }
    } on TimeoutException {
      debugPrint('Error al guardar mensaje: timeout de $_timeout');
      return null;
    } catch (e) {
      debugPrint('Error al guardar mensaje: $e');
      return null;
    }
  }

  String? _imagePath(Object? imageFile) {
    if (imageFile == null) return null;
    try {
      final path = (imageFile as dynamic).path;
      if (path is String && path.trim().isNotEmpty) {
        return path;
      }
    } catch (_) {}
    return null;
  }
}
