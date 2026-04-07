import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionStorage {
  const SessionStorage({
    FlutterSecureStorage? secureStorage,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const String _tokenKey = 'token';
  final FlutterSecureStorage _secureStorage;

  Future<String?> readToken() async {
    final secureToken = (await _secureStorage.read(key: _tokenKey))?.trim();
    if (secureToken != null && secureToken.isNotEmpty) {
      return secureToken;
    }

    // Backward-compat migration from shared_preferences.
    final prefs = await SharedPreferences.getInstance();
    final legacyToken = prefs.getString(_tokenKey)?.trim();
    if (legacyToken != null && legacyToken.isNotEmpty) {
      await _secureStorage.write(key: _tokenKey, value: legacyToken);
      await prefs.remove(_tokenKey);
      return legacyToken;
    }

    return null;
  }

  Future<void> writeToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token.trim());
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<void> clearToken() async {
    await _secureStorage.delete(key: _tokenKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<bool> hasToken() async {
    return (await readToken()) != null;
  }
}
