import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/screens/main_shell.dart';
import 'package:mobile_app/services/auth_service.dart';
import 'package:mobile_app/services/library.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_server.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openProfile(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(411, 1600);
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'token': 't',
    'name': 'a',
    'email': 'a@example.com',
  });
  await loadSession();
  await tester.pumpWidget(const MaterialApp(home: MainShell()));
  await tester.pumpAndSettle();
  await _tap(tester, find.text('Profil').last);
}

void main() {
  setUp(startFakeServer);

  testWidgets('admin olmayan yönetim düğmesini görmez', (tester) async {
    await _openProfile(tester);
    expect(find.text('Çıkış yap'), findsOneWidget);
    expect(find.text('Örnek modelleri yönet'), findsNothing);
  });

  testWidgets('adminin eklediği model sıra takibiyle örneklerde çıkar', (
    tester,
  ) async {
    server.isAdmin = true;
    await _openProfile(tester);
    await _tap(tester, find.text('Örnek modelleri yönet'));
    await _tap(tester, find.text('Yeni örnek model'));

    await _tap(tester, find.text('Kaydet'));
    expect(find.text('Model adı boş olamaz.'), findsOneWidget);
    expect(find.text('En az bir sıra yaz.'), findsOneWidget);

    final name = find.byType(TextFormField).first;
    await tester.enterText(name, 'Çiçek');
    await tester.enterText(find.byType(TextFormField).last, '6 sc\n6 sc');

    // Kayıt başarısızsa form ve yazılanlar kalır.
    server.down = true;
    await _tap(tester, find.text('Kaydet'));
    expect(find.textContaining('Sunucuya ulaşılamadı'), findsOneWidget);
    expect(find.text('Çiçek'), findsOneWidget);
    server.down = false;
    await _tap(tester, find.text('Kaydet'));
    expect(server.samples.single['name'], 'Çiçek');

    await _tap(tester, find.text('Çiçek'));
    expect(find.text('6 sc\n6 sc'), findsOneWidget);
    await tester.enterText(name, 'Papatya');
    await _tap(tester, find.text('Kaydet'));
    expect(server.samples.single['name'], 'Papatya');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Ana sayfa'));
    await _tap(tester, find.text('Papatya'));
    expect(find.textContaining('magic ring'), findsOneWidget);
    await _tap(tester, find.text('Sıra 1: 6 sc [6]'));
    expect(server.progress, {'ornek_1': 1});
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Profil').last);
    expect(find.text('1 / 2 sıra'), findsOneWidget);
    await _tap(tester, find.text('Örnek modelleri yönet'));
    await _tap(tester, find.byTooltip('Sil'));
    await _tap(tester, find.text('Sil'));
    expect(server.samples, isEmpty);
    expect(library.value!.samples, isEmpty);
    expect(find.text('Henüz eklediğin model yok'), findsOneWidget);
  });
}
