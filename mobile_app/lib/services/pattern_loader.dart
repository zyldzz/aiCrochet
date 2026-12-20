import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/pattern.dart';

// Veri setindeki gerçek parçalar (data/labels ve data/images).
const List<String> _sampleIds = [
  'circle01',
  'circle03',
  'circle04',
  'square01',
];

Future<List<CrochetPattern>> loadSamplePatterns() async {
  final patterns = <CrochetPattern>[];

  for (final id in _sampleIds) {
    final text = await rootBundle.loadString('assets/patterns/$id.json');
    final json = jsonDecode(text) as Map<String, dynamic>;
    patterns.add(
      CrochetPattern.fromJson(
        json,
        id: id,
        photoAsset: 'assets/photos/$id.jpg',
      ),
    );
  }

  return patterns;
}
