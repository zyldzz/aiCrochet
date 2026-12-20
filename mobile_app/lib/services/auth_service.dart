import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_service.dart';

import 'package:shared_preferences/shared_preferences.dart';

// Giriş yapınca dolar. Şimdilik bellekte, uygulama kapanınca silinir.
String? authToken;
String? userName;

Future<String?> login(String email, String password) async {
  try {
    final r = await http
        .post(
          Uri.parse('$apiBaseUrl/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) return errorOf(r);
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
    if (r.statusCode != 201) return errorOf(r);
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

/// Girişte alınmadığı için ilk seferde sunucudan istenir, sonra telefondan okunur.
Future<String?> loadEmail() async {
  final prefs = await SharedPreferences.getInstance();
  final stored = prefs.getString('email');
  final token = authToken;
  if (stored != null || token == null) return stored;
  try {
    final r = await http
        .get(
          Uri.parse('$apiBaseUrl/me'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(const Duration(seconds: 15));
    // Beklerken çıkış yapıldıysa eski hesabın e-postası saklanmamalı.
    if (r.statusCode != 200 || authToken != token) return null;
    final email = jsonDecode(utf8.decode(r.bodyBytes))['email'] as String;
    await prefs.setString('email', email);
    return email;
  } catch (_) {
    return null;
  }
}

Future<void> logout() async {
  authToken = null;
  userName = null;
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('token');
  await prefs.remove('name');
  await prefs.remove('email');
}
