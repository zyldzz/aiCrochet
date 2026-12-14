import 'dart:convert';

import 'package:http/http.dart' as http;

// Android emülatör için 10.0.2.2 bilgisayarın localhost'udur.
// Telefon USB ile bağlı ve `adb reverse tcp:8000 tcp:8000` çalıştırılmış olmalı.
const String apiBaseUrl = 'http://127.0.0.1:8000';

Future<Map<String, dynamic>> analyzeImage(String path) async {
  final request = http.MultipartRequest(
    'POST',
    Uri.parse('$apiBaseUrl/analyze'),
  );
  request.files.add(await http.MultipartFile.fromPath('image', path));

  final streamed = await request.send().timeout(const Duration(seconds: 60));
  final response = await http.Response.fromStream(streamed);

  if (response.statusCode != 200) {
    throw Exception('Sunucu hatası (${response.statusCode}): ${response.body}');
  }
  return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
}
