import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/screens/main_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _openApp(WidgetTester tester) async {
  // Yeni anahtar, uygulamanın kapanıp yeniden açılmasını taklit eder.
  await tester.runAsync(() async {
    await tester.pumpWidget(
      MaterialApp(key: UniqueKey(), home: const MainShell()),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('beğeniler yeniden açılınca korunur', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 914);
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => '.',
    );
    // Artık var olmayan bir model kaydı uygulamayı bozmamalı.
    SharedPreferences.setMockInitialValues({
      'liked': ['silinmis_model'],
    });
    await _openApp(tester);
    expect(find.byIcon(Icons.favorite), findsNothing);

    await tester.tap(find.byTooltip('Kaydet').first);
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('liked'), ['circle01']);

    await _openApp(tester);
    expect(find.byIcon(Icons.favorite), findsOneWidget);

    await tester.tap(find.byTooltip('Kaydedilenlerden çıkar'));
    await tester.pumpAndSettle();
    expect(prefs.getStringList('liked'), isEmpty);
  });
}
