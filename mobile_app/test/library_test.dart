import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/services/library.dart';

import 'fake_server.dart';

void main() {
  setUp(startFakeServer);

  test('analiz hesaba kaydedilir, yeniden yüklenir ve silinir', () async {
    final dir = await Directory.systemTemp.createTemp('stitchpal_test');
    addTearDown(() => dir.delete(recursive: true));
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

    await loadLibrary();
    final id = (await savePattern(analysis, photo.path)).id!;
    expect(library.value!.saved.single.id, id);

    clearLibrary();
    await loadLibrary();
    final loaded = library.value!.saved.single;
    expect(loaded.title, 'Daire - Açık mavi');
    expect(loaded.rows.single.text, 'Sıra 1: 6 sc [6]');
    expect(loaded.warnings, hasLength(1));
    expect(loaded.photoUrl, endsWith('/saved/$id/photo'));

    await saveProgress(id, 1);

    server.down = true;
    await expectLater(deletePattern(id), throwsA(isA<HttpException>()));
    expect(library.value!.saved, hasLength(1));

    server.down = false;
    await deletePattern(id);
    expect(library.value!.saved, isEmpty);
    expect(library.value!.progress, isEmpty);
    expect(server.saved, isEmpty);
  });
}
