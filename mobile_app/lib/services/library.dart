import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/pattern.dart';
import 'api_service.dart';
import 'auth_service.dart';

/// Hesapta saklanan her şey: kayıtlı modeller, beğeniler ve sıra ilerlemesi.
class Library {
  const Library({
    this.saved = const [],
    this.liked = const {},
    this.progress = const {},
  });

  /// Fotoğraftan üretilip kaydedilen modeller, en yenisi başta.
  final List<CrochetPattern> saved;
  final Set<String> liked;

  /// Model id'sine göre tamamlanan sıra sayısı.
  final Map<String, int> progress;

  Library copyWith({
    List<CrochetPattern>? saved,
    Set<String>? liked,
    Map<String, int>? progress,
  }) => Library(
    saved: saved ?? this.saved,
    liked: liked ?? this.liked,
    progress: progress ?? this.progress,
  );
}

/// null: hesaptan henüz okunmadı.
final library = ValueNotifier<Library?>(null);

/// Son okuma başarısızsa nedeni.
final libraryError = ValueNotifier<String?>(null);

// Testlerde değiştirilir.
http.Client libraryClient = http.Client();

Map<String, String> get authHeaders => {'Authorization': 'Bearer $authToken'};

/// Sunucuya istek atar; başarısızsa açıklamasıyla [HttpException] fırlatır.
Future<Map<String, dynamic>> _send(http.BaseRequest request) async {
  request.headers.addAll(authHeaders);
  final http.Response r;
  try {
    r = await libraryClient
        .send(request)
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 15));
  } catch (_) {
    throw const HttpException('Sunucuya ulaşılamadı. Sunucu açık mı?');
  }
  if (r.statusCode >= 300) throw HttpException(errorOf(r));
  return jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
}

http.Request _request(String method, String path) =>
    http.Request(method, Uri.parse('$apiBaseUrl/$path'));

Future<void> loadLibrary() async {
  final token = authToken;
  libraryError.value = null;
  try {
    final data = await _send(_request('GET', 'library'));
    // Beklerken çıkış yapıldıysa eski hesabın kayıtları gösterilmemeli.
    if (authToken != token) return;
    library.value = Library(
      saved: [
        for (final entry in data['saved'] as List)
          _fromEntry(entry as Map<String, dynamic>),
      ],
      liked: (data['liked'] as List).cast<String>().toSet(),
      progress: (data['progress'] as Map).cast<String, int>(),
    );
  } on HttpException catch (e) {
    if (authToken == token) libraryError.value = e.message;
  }
}

void clearLibrary() {
  library.value = null;
  libraryError.value = null;
}

// Değişiklikler önce sunucuya yazılır, ekrana ancak başarılıysa yansır.
void _update(Library Function(Library) change) {
  final current = library.value;
  if (current != null) library.value = change(current);
}

/// [analysis], /analyze ucunun cevabıdır.
Future<CrochetPattern> savePattern(
  Map<String, dynamic> analysis,
  String imagePath,
) async {
  final request = http.MultipartRequest('POST', Uri.parse('$apiBaseUrl/saved'))
    ..fields['analysis'] = jsonEncode(analysis)
    ..files.add(await http.MultipartFile.fromPath('image', imagePath));
  final id = (await _send(request))['id'];
  final pattern = _fromEntry({...analysis, 'id': id});
  _update((l) => l.copyWith(saved: [pattern, ...l.saved]));
  return pattern;
}

Future<void> deletePattern(String id) async {
  await _send(_request('DELETE', 'saved/$id'));
  _update(
    (l) => l.copyWith(
      saved: [
        for (final p in l.saved)
          if (p.id != id) p,
      ],
      progress: {...l.progress}..remove(id),
    ),
  );
}

Future<void> setLiked(String id, bool liked) async {
  await _send(_request(liked ? 'PUT' : 'DELETE', 'likes/$id'));
  _update(
    (l) => l.copyWith(
      liked: liked ? {...l.liked, id} : ({...l.liked}..remove(id)),
    ),
  );
}

Future<void> saveProgress(String id, int done) async {
  final request = _request('PUT', 'progress/$id')
    ..headers['Content-Type'] = 'application/json'
    ..body = jsonEncode({'done': done});
  await _send(request);
  _update((l) => l.copyWith(progress: {...l.progress, id: done}));
}

CrochetPattern _fromEntry(Map<String, dynamic> entry) {
  final id = entry['id'] as String;
  return CrochetPattern.fromJson(
    entry['pattern'] as Map<String, dynamic>,
    id: id,
    photoUrl: '$apiBaseUrl/saved/$id/photo',
    warnings: (entry['errors'] as List).cast<String>(),
    isStub: entry['stub'] == true,
  );
}
