import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

// Android emülatör için 10.0.2.2 bilgisayarın localhost'udur.
// Telefon USB ile bağlı ve `adb reverse tcp:8000 tcp:8000` çalıştırılmış olmalı.
const String apiBaseUrl = 'http://127.0.0.1:8000';

/// Sunucunun gönderdiği hata açıklaması.
String errorOf(http.Response r) {
  try {
    final detail = jsonDecode(utf8.decode(r.bodyBytes))['detail'];
    if (detail is String) return detail;
  } catch (_) {}
  return 'Sunucu hatası (${r.statusCode})';
}

Future<Map<String, dynamic>> analyzeImage(String path) async {
  final request = http.MultipartRequest(
    'POST',
    Uri.parse('$apiBaseUrl/analyze'),
  );
  request.files.add(await http.MultipartFile.fromPath('image', path));

  // Backend modeli 120 saniyeye kadar bekler; uygulama ondan önce vazgeçmemeli.
  final streamed = await request.send().timeout(const Duration(seconds: 150));
  final response = await http.Response.fromStream(streamed);

  if (response.statusCode != 200) {
    throw HttpException(errorOf(response));
  }
  return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
}
