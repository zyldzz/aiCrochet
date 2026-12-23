import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/pattern.dart';
import 'package:mobile_app/screens/chart_page.dart';
import 'package:mobile_app/services/library.dart';
import 'package:mobile_app/theme.dart';
import 'package:mobile_app/widgets/stitch_chart.dart';

import 'fake_server.dart';

CrochetPattern _label(String name) => CrochetPattern.fromJson(
  jsonDecode(File('../data/labels/$name.json').readAsStringSync())
      as Map<String, dynamic>,
);

void main() {
  testWidgets('sıralar arasında gezilir ve düz cümleyle anlatılır', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: ChartPage(pattern: _label('circle03_a')),
      ),
    );
    expect(find.text('Sıra 1 / 4'), findsOneWidget);
    expect(find.text('yarım direk (hdc)'), findsOneWidget);

    await tester.tap(find.byTooltip('Sonraki sıra'));
    await tester.pump();
    expect(
      find.text(
        'Şunu 8 kez tekrarla: 1 artış.\n'
        'Artış için aynı ilmeğe 2 yarım direk yap.\n'
        'Sıra bitince 16 ilmeğin olmalı.',
      ),
      findsOneWidget,
    );

    // Tarif dokununca açılır.
    expect(find.textContaining('Aynı ilmeğin içine 2'), findsNothing);
    await tester.ensureVisible(find.text('artış (inc)'));
    await tester.tap(find.text('artış (inc)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Aynı ilmeğin içine 2'), findsOneWidget);
  });

  testWidgets('biten model son sırada açılır', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ChartPage(pattern: _label('square01_a'), initialRow: 10),
      ),
    );
    expect(find.text('Sıra 10 / 10'), findsOneWidget);
    expect(find.byType(StitchChart), findsOneWidget);
  });

  testWidgets('sıra şemada işaretlenir ve geri alınır', (tester) async {
    startFakeServer();
    await loadLibrary();
    const pattern = CrochetPattern(
      id: 'test',
      shape: 'circle',
      colors: [],
      rows: [
        PatternRow(no: 1, stitches: [StitchGroup(type: 'sc', count: 6)]),
        PatternRow(no: 2, stitches: [StitchGroup(type: 'inc', count: 6)]),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: const ChartPage(pattern: pattern),
      ),
    );

    // Sıra atlanamaz.
    await tester.tap(find.byTooltip('Sonraki sıra'));
    await tester.pump();
    expect(find.text('Bu sırayı yaptım'), findsNothing);
    await tester.tap(find.text('Önce sıra 1 bitmeli, oraya git'));
    await tester.pump();

    // İşaretleyince sonraki sıraya geçer.
    await tester.tap(find.text('Bu sırayı yaptım'));
    await tester.pumpAndSettle();
    expect(server.progress['test'], 1);
    expect(find.text('Sıra 2 / 2'), findsOneWidget);

    // Bağlantı koparsa işaret konmaz, neden söylenir.
    server.down = true;
    await tester.tap(find.text('Bu sırayı yaptım'));
    await tester.pumpAndSettle();
    expect(find.text('Sunucuya ulaşılamadı. Sunucu açık mı?'), findsOneWidget);
    expect(find.text('Bu sırayı yaptım'), findsOneWidget);
    server.down = false;

    await tester.tap(find.text('Bu sırayı yaptım'));
    await tester.pumpAndSettle();
    expect(find.text('Bütün sıralar tamamlandı!'), findsOneWidget);

    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(server.progress['test'], 1);
    expect(find.text('Bu sırayı yaptım'), findsOneWidget);
  });

  testWidgets('modelin uydurduğu dev sıra çizilmez', (tester) async {
    const pattern = CrochetPattern(
      shape: 'circle',
      colors: [],
      rows: [
        PatternRow(no: 1, stitches: [StitchGroup(type: 'sc', count: 9999999)]),
      ],
    );
    await tester.pumpWidget(
      const MaterialApp(home: ChartPage(pattern: pattern)),
    );
    expect(find.byType(StitchChart), findsNothing);
  });
}
