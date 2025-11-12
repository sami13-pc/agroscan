import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';

class ApiService {
  // Cambia automáticamente la IP según el entorno
  final String baseUrl = Platform.isAndroid
      ? 'http://10.0.2.2:8000/api' // Para Android Emulator
      : 'http://127.0.0.1:8000/api'; // Para Windows / Web / iOS

  // =====================================
  // 🔐 UTILIDAD: HEADERS CON TOKEN JWT
  // =====================================
  Future<Map<String, String>> _headersWithAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    };
  }

  // ==========================
  // 🔹 AUTH (REGISTRO / LOGIN)
  // ==========================

  // Registro
  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/register');
    final res = await http.post(url, body: {
      'name': name,
      'email': email,
      'password': password,
    });

    if (res.statusCode == 201) {
      final data = jsonDecode(res.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['token']);
      return data;
    } else {
      return {'error': true, 'message': 'Error al registrar usuario'};
    }
  }

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/login');
    final res = await http.post(url, body: {
      'email': email,
      'password': password,
    });

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', data['token']);
      return data;
    } else {
      return {'error': true, 'message': 'Credenciales incorrectas'};
    }
  }

  // Obtener usuario autenticado
  Future<Map<String, dynamic>?> getMe() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) return null;

    final url = Uri.parse('$baseUrl/me');
    final res = await http.get(url, headers: await _headersWithAuth());

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      return null;
    }
  }

  // Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token != null) {
      final url = Uri.parse('$baseUrl/auth/logout');
      await http.post(url, headers: await _headersWithAuth());
    }
    await prefs.remove('token');
  }

  // ==========================
  // 💬 CHAT (CHATS Y MENSAJES)
  // ==========================

  // Obtener todos los chats del usuario autenticado
  Future<List<dynamic>> getChats() async {
    final url = Uri.parse('$baseUrl/chats');
    final res = await http.get(url, headers: await _headersWithAuth());

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      print('⚠️ Error al cargar chats: ${res.body}');
      return [];
    }
  }

  // Crear un nuevo chat
  Future<Map<String, dynamic>?> createChat({required String title}) async {
    final url = Uri.parse('$baseUrl/chats');

    final res = await http.post(
      url,
      headers: await _headersWithAuth(),
      body: {'title': title},
    );

    if (res.statusCode == 201 || res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      print('⚠️ Error al crear chat: ${res.body}');
      return null;
    }
  }

  // Obtener mensajes de un chat específico
  Future<List<dynamic>> getMessages(int chatId) async {
    final url = Uri.parse('$baseUrl/chats/$chatId/messages');
    final res = await http.get(url, headers: await _headersWithAuth());

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      print('⚠️ Error al obtener mensajes: ${res.body}');
      return [];
    }
  }

  // Guardar mensaje en un chat (soporta texto + imagen)
  Future<Map<String, dynamic>?> saveMessage({
    required int chatId,
    required String prompt,
    required String response,
    File? imageFile,
  }) async {
    final uri = Uri.parse('$baseUrl/messages');

    if (imageFile != null) {
      // Si hay imagen: usamos multipart
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(await _headersWithAuth());
      request.fields['chat_id'] = chatId.toString();
      request.fields['prompt'] = prompt;
      request.fields['response'] = response;
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

      final streamed = await request.send();
      final res = await http.Response.fromStream(streamed);

      if (res.statusCode == 201) {
        return jsonDecode(res.body);
      } else {
        print('⚠️ Error al guardar mensaje con imagen: ${res.body}');
        return null;
      }
    } else {
      // Si no hay imagen: POST normal
      final res = await http.post(
        uri,
        headers: await _headersWithAuth(),
        body: {
          'chat_id': chatId.toString(),
          'prompt': prompt,
          'response': response,
        },
      );

      if (res.statusCode == 201 || res.statusCode == 200) {
        return jsonDecode(res.body);
      } else {
        print('⚠️ Error al guardar mensaje: ${res.body}');
        return null;
      }
    }
  }
}
