import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/pattern.dart';
import 'package:mobile_app/screens/row_tracker_page.dart';
import 'package:mobile_app/widgets/pattern_card.dart';

import 'fake_server.dart';

const _pattern = CrochetPattern(
  id: 'test',
  shape: 'circle',
  colors: ['red'],
  start: 'magic_ring',
  rows: [
    PatternRow(no: 1, stitches: [StitchGroup(type: 'sc', count: 6)], total: 6),
    PatternRow(
      no: 2,
      stitches: [StitchGroup(type: 'inc', count: 1)],
      repeat: 6,
      total: 12,
    ),
    PatternRow(no: 3, stitches: [StitchGroup(type: 'sc', count: 12)]),
  ],
);

Future<void> _open(WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(home: RowTrackerPage(pattern: _pattern)),
  );
  await tester.pumpAndSettle();
}

int? _saved() => server.progress['test'];

void main() {
  setUp(startFakeServer);

  testWidgets('sırayı işaretler, kaydeder ve geri alır', (tester) async {
    await _open(tester);
    expect(find.text('0 / 3 sıra tamamlandı'), findsOneWidget);
    expect(find.text('Sıra 2: (1 inc) x6 [12]'), findsOneWidget);
    expect(find.text('Başlangıç: Sihirli halka (magic ring)'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).at(0));
    await tester.pumpAndSettle();
    expect(find.text('1 / 3 sıra tamamlandı'), findsOneWidget);
    expect(_saved(), 1);

    await tester.tap(find.byTooltip('Son sırayı geri al'));
    await tester.pumpAndSettle();
    expect(find.text('0 / 3 sıra tamamlandı'), findsOneWidget);
    expect(_saved(), 0);
  });

  testWidgets('sunucu kapalıyken işaretlenmez, pattern okunur', (tester) async {
    server.down = true;
    await _open(tester);
    expect(find.text('Kayıtların yüklenemedi'), findsOneWidget);
    expect(find.text('Sıra 1: 6 sc [6]'), findsOneWidget);
    await tester.tap(find.byType(Checkbox).at(0));
    await tester.pumpAndSettle();
    expect(find.text('0 / 3 sıra tamamlandı'), findsOneWidget);

    server.down = false;
    server.progress['test'] = 1;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 3 sıra tamamlandı'), findsOneWidget);

    // Kayıt sırasında bağlantı koparsa işaret konmaz, neden söylenir.
    server.down = true;
    await tester.tap(find.byType(Checkbox).at(1));
    await tester.pumpAndSettle();
    expect(find.text('1 / 3 sıra tamamlandı'), findsOneWidget);
    expect(find.text('Sunucuya ulaşılamadı. Sunucu açık mı?'), findsOneWidget);
  });

  testWidgets('sıra atlanamaz', (tester) async {
    await _open(tester);
    await tester.tap(find.byType(Checkbox).at(2));
    await tester.pumpAndSettle();
    expect(find.text('0 / 3 sıra tamamlandı'), findsOneWidget);
  });

  testWidgets('kayıtlı ilerlemeyi okur ve onayla sıfırlar', (tester) async {
    server.progress['test'] = 3;
    await _open(tester);
    expect(find.text('3 / 3 sıra - tamamlandı!'), findsOneWidget);

    await tester.tap(find.byTooltip('Takibi sıfırla'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(_saved(), 3);

    await tester.tap(find.byTooltip('Takibi sıfırla'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sıfırla'));
    await tester.pumpAndSettle();
    expect(find.text('0 / 3 sıra tamamlandı'), findsOneWidget);
    expect(_saved(), 0);
  });

  testWidgets('modele dokununca takipçi açılır', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PatternCard(
            pattern: _pattern,
            isLiked: false,
            onLikeTap: () {},
          ),
        ),
      ),
    );
    await tester.tap(find.text('Daire - Kırmızı'));
    await tester.pumpAndSettle();
    expect(find.byType(RowTrackerPage), findsOneWidget);
  });
}
