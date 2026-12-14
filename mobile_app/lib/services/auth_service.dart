import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_service.dart';

import 'package:shared_preferences/shared_preferences.dart';

// Giriş yapınca dolar. Şimdilik bellekte, uygulama kapanınca silinir.
String? authToken;
String? userName;

String _errorOf(http.Response r) {
  try {
    final detail = jsonDecode(utf8.decode(r.bodyBytes))['detail'];
    if (detail is String) return detail;
  } catch (_) {}
  return 'Sunucu hatası (${r.statusCode})';
}

Future<String?> login(String email, String password) async {
  try {
    final r = await http
        .post(
          Uri.parse('$apiBaseUrl/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) return _errorOf(r);
    final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    authToken = data['token'] as String;
    userName = data['name'] as String;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', authToken!);
    await prefs.setString('name', userName!);
    return null;
  } catch (_) {
    return 'Sunucuya ulaşılamadı. Sunucu açık mı?';
  }
}

Future<String?> register(String name, String email, String password) async {
  try {
    final r = await http
        .post(
          Uri.parse('$apiBaseUrl/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'name': name,
            'email': email,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 201) return _errorOf(r);
    return null;
  } catch (_) {
    return 'Sunucuya ulaşılamadı. Sunucu açık mı?';
  }
}

Future<bool> loadSession() async {
  final prefs = await SharedPreferences.getInstance();
  authToken = prefs.getString('token');
  userName = prefs.getString('name');
  return authToken != null;
}

Future<void> logout() async {
  authToken = null;
  userName = null;
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('token');
  await prefs.remove('name');
}
