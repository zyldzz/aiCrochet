import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/services/saved_patterns.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('stitchpal_test');
    addTearDown(() => dir.delete(recursive: true));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    SharedPreferences.setMockInitialValues({});
    savedPatterns.value = [];
  });

  test('analiz kaydedilir, yeniden yüklenir ve silinir', () async {
    final photo = File('${dir.path}/kirpilan.jpg')..writeAsBytesSync([1, 2, 3]);
    final analysis = {
      'stub': false,
      'errors': ['Sıra 2: 5 stitch tüketiyor ama önceki sıra 6 üretti'],
      'pattern': {
        'shape': 'circle',
        'colors': ['light blue'],
        'start': 'magic_ring',
        'rows': [
          {
            'no': 1,
            'stitches': [
              {'type': 'sc', 'count': 6},
            ],
            'repeat': 1,
            'total': 6,
          },
        ],
      },
    };

    final id = (await savePattern(analysis, photo.path)).id!;
    await savePattern(analysis, photo.path);
    photo.deleteSync();

    savedPatterns.value = [];
    await loadSavedPatterns();
    expect(savedPatterns.value, hasLength(2));
    final loaded = savedPatterns.value.last; // en eski sonda
    expect(loaded.id, id);
    expect(loaded.title, 'Daire - Açık mavi');
    expect(loaded.rows.single.text, 'Sıra 1: 6 sc [6]');
    expect(loaded.warnings, hasLength(1));
    expect(File(loaded.photoPath!).readAsBytesSync(), [1, 2, 3]);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('progress_$id', 1);
    await deletePattern(id);
    expect(savedPatterns.value.single.id, isNot(id));
    expect(prefs.getStringList('analyses'), hasLength(1));
    expect(prefs.getInt('progress_$id'), isNull);
    expect(File(loaded.photoPath!).existsSync(), isFalse);
  });
}
