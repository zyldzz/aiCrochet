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

  Future<http.Response> handle(http.Request r) async {
    if (down) throw http.ClientException('kapalı');
    final id = r.url.pathSegments.last;
    Object body = {'ok': true};
    switch ((r.method, r.url.pathSegments.first)) {
      case ('GET', 'library'):
        body = {'saved': saved, 'liked': liked.toList(), 'progress': progress};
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
      default:
        return http.Response('{}', 404);
    }
    return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
  }
}

late FakeServer server;

void startFakeServer() {
  server = FakeServer();
  clearLibrary();
  libraryClient = MockClient((r) => server.handle(r));
}
