import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pattern.dart';

const _key = 'analyses';

/// Fotoğraftan üretilip kaydedilen modeller, en yenisi başta.
final savedPatterns = ValueNotifier<List<CrochetPattern>>([]);

Future<void> loadSavedPatterns() async {
  final prefs = await SharedPreferences.getInstance();
  final dir = await getApplicationDocumentsDirectory();
  savedPatterns.value = [
    for (final entry in prefs.getStringList(_key) ?? <String>[])
      _fromEntry(jsonDecode(entry) as Map<String, dynamic>, dir),
  ];
}

/// [analysis], /analyze ucunun cevabıdır.
Future<CrochetPattern> savePattern(
  Map<String, dynamic> analysis,
  String imagePath,
) async {
  final id = 'analiz_${DateTime.now().microsecondsSinceEpoch}';
  final entry = {'id': id, ...analysis};
  final dir = await getApplicationDocumentsDirectory();
  // Kırpılan fotoğraf önbellekte durur ve silinebilir; kalıcı klasöre kopyala.
  await File(imagePath).copy(_photoFile(dir, id).path);

  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(_key, [
    jsonEncode(entry),
    ...?prefs.getStringList(_key),
  ]);
  final pattern = _fromEntry(entry, dir);
  savedPatterns.value = [pattern, ...savedPatterns.value];
  return pattern;
}

Future<void> deletePattern(String id) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(_key, [
    for (final entry in prefs.getStringList(_key) ?? <String>[])
      if ((jsonDecode(entry) as Map<String, dynamic>)['id'] != id) entry,
  ]);
  await prefs.remove('progress_$id');
  savedPatterns.value = [
    for (final p in savedPatterns.value)
      if (p.id != id) p,
  ];
  final photo = _photoFile(await getApplicationDocumentsDirectory(), id);
  if (await photo.exists()) await photo.delete();
}

File _photoFile(Directory dir, String id) => File('${dir.path}/$id.jpg');

CrochetPattern _fromEntry(Map<String, dynamic> entry, Directory dir) {
  final id = entry['id'] as String;
  return CrochetPattern.fromJson(
    entry['pattern'] as Map<String, dynamic>,
    id: id,
    photoPath: _photoFile(dir, id).path,
    warnings: (entry['errors'] as List).cast<String>(),
    isStub: entry['stub'] == true,
  );
}
