import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_app/services/library.dart';

/// Testlerde src/api.py içindeki hesap uçlarının yerine geçer.
class FakeServer {
  bool down = false;
  final List<Map<String, dynamic>> saved = [];
  final Set<String> liked = {};
  final Map<String, int> progress = {};
  bool isAdmin = false;
  final List<Map<String, dynamic>> samples = [];

  Future<http.Response> handle(http.Request r) async {
    if (down) throw http.ClientException('kapalı');
    final id = r.url.pathSegments.last;
    Object body = {'ok': true};
    switch ((r.method, r.url.pathSegments.first)) {
      case ('GET', 'library'):
        body = {
          'saved': saved,
          'liked': liked.toList(),
          'progress': progress,
          'is_admin': isAdmin,
          'samples': samples,
        };
      case ('POST', 'saved'):
        final json = RegExp(r'\{"stub".*\}')
            .firstMatch(utf8.decode(r.bodyBytes, allowMalformed: true))![0]!;
        body = {'id': 'analiz_${saved.length + 1}'};
        saved.insert(0, {...jsonDecode(json) as Map, ...body as Map});
      case ('DELETE', 'saved'):
        saved.removeWhere((s) => s['id'] == id);
        progress.remove(id);
      case ('PUT', 'likes'):
        liked.add(id);
      case ('DELETE', 'likes'):
        liked.remove(id);
      case ('PUT', 'progress'):
        progress[id] = jsonDecode(r.body)['done'] as int;
      case ('POST', 'samples'):
        body = _sample('ornek_${samples.length + 1}', r);
        samples.add(body as Map<String, dynamic>);
      case ('PUT', 'samples'):
        body = _sample(id, r);
        samples[samples.indexWhere((s) => s['id'] == id)] =
            body as Map<String, dynamic>;
      case ('DELETE', 'samples'):
        samples.removeWhere((s) => s['id'] == id);
      default:
        return http.Response('{}', 404);
    }
    return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
  }
}

/// Sıraları çözmez; her satırı "6 sc" sayar.
Map<String, dynamic> _sample(String id, http.Request r) {
  final text = utf8.decode(r.bodyBytes);
  String field(String name) =>
      RegExp('name="$name"\\r\\n(?:.+\\r\\n)*\\r\\n([^]*?)\\r\\n--')
          .firstMatch(text)![1]!;
  return {
    'id': id,
    'name': field('name'),
    'photo_id': null,
    'pattern': {
      'shape': field('shape'),
      'colors': <String>[],
      'start': field('start').isEmpty ? null : field('start'),
      'rows': [
        for (final (i, _) in field('rows').trim().split('\n').indexed)
          {
            'no': i + 1,
            'stitches': [
              {'type': 'sc', 'count': 6},
            ],
            'total': 6,
          },
      ],
    },
  };
}

late FakeServer server;

void startFakeServer() {
  server = FakeServer();
  clearLibrary();
  libraryClient = MockClient((r) => server.handle(r));
}
