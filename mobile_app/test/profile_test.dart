import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/pattern.dart';
import 'package:mobile_app/screens/profile_page.dart';
import 'package:mobile_app/services/auth_service.dart';
import 'package:mobile_app/services/library.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_server.dart';

CrochetPattern _pattern(String id, String color) => CrochetPattern(
  id: id,
  shape: 'circle',
  colors: [color],
  rows: [
    for (var i = 1; i <= 3; i++)
      PatternRow(
        no: i,
        stitches: const [StitchGroup(type: 'sc', count: 6)],
      ),
  ],
);

void main() {
  testWidgets('profil: kimlik, sayılar, devam edenler, çıkış', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 914);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'token': 't',
      'name': 'irem',
      'email': 'irem@example.com',
    });
    startFakeServer();
    server.progress.addAll({'a': 1, 'b': 3, 'silinmis': 2});
    server.liked.addAll(['x1', 'x2', 'x3', 'x4', 'x5']);
    await loadSession();
    await loadLibrary();
    await tester.pumpWidget(
      MaterialApp(
        home: ValueListenableBuilder(
          valueListenable: library,
          builder: (_, value, _) => ProfilePage(
            samples: [_pattern('a', 'red'), _pattern('b', 'blue')],
            library: value,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('İ'), findsOneWidget);
    expect(find.text('irem@example.com'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('1'), findsOneWidget); // Tamamlanan
    expect(find.text('1 / 3 sıra'), findsOneWidget);
    expect(find.text('Daire - Mavi'), findsNothing);

    // Takipçide ilerleyince profil kendiliğinden güncellenir.
    await tester.tap(find.text('Daire - Kırmızı'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile).at(1));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('2 / 3 sıra'), findsOneWidget);

    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(authToken, 't');

    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çıkış yap').last);
    await tester.pumpAndSettle();
    expect(find.text('Giriş yap'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('token'), isNull);
    expect(prefs.getString('email'), isNull);
    expect(server.progress['a'], 2);
    expect(library.value, isNull);
  });
}
