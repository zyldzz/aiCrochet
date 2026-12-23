import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/models/pattern.dart';
import 'package:mobile_app/screens/admin_page.dart';
import 'package:mobile_app/screens/chart_page.dart';
import 'package:mobile_app/screens/create_page.dart';
import 'package:mobile_app/screens/home_page.dart';
import 'package:mobile_app/screens/login_page.dart';
import 'package:mobile_app/screens/profile_page.dart';
import 'package:mobile_app/screens/register_page.dart';
import 'package:mobile_app/screens/row_tracker_page.dart';
import 'package:mobile_app/screens/sample_form_page.dart';
import 'package:mobile_app/services/library.dart';
import 'package:mobile_app/theme.dart';
import 'package:mobile_app/widgets/stitch_motif.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_server.dart';

void main() {
  final pages = <String, Widget>{
    'ana sayfa': HomePage(
      onCreateTap: () {},
      patterns: const <CrochetPattern>[logoPattern],
      liked: const {},
      onLikeTap: (_) {},
    ),
    'oluştur': const CreatePage(),
    'sıra takipçisi': const RowTrackerPage(pattern: logoPattern),
    'şema': const ChartPage(pattern: logoPattern),
    'giriş': const LoginPage(),
    'kayıt': const RegisterPage(),
    'profil': const ProfilePage(
      samples: [logoPattern],
      library: Library(isAdmin: true),
    ),
    'admin': const AdminPage(),
    'örnek model formu': const SampleFormPage(sample: logoPattern),
  };

  for (final MapEntry(key: name, value: page) in pages.entries) {
    // Taşma olursa Flutter hata fırlatır ve test kalır.
    testWidgets('yan çevrilince taşmaz: $name', (tester) async {
      SharedPreferences.setMockInitialValues({});
      startFakeServer();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(780, 280);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(theme: appTheme, home: page));
      await tester.pumpAndSettle();
    });
  }
}
