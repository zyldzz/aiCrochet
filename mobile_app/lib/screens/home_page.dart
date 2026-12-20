import 'package:flutter/material.dart';

import '../models/pattern.dart';
import '../widgets/pattern_card.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.onCreateTap,
    required this.patterns,
    required this.liked,
    required this.onLikeTap,
  });

  final VoidCallback onCreateTap;
  final List<CrochetPattern> patterns;
  final Set<int> liked;
  final void Function(int) onLikeTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('StitchPal')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: InkWell(
              onTap: onCreateTap,
              child: const Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.add_photo_alternate, size: 48),
                    SizedBox(height: 8),
                    Text(
                      'Yeni model oluştur',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text('Tığ işi fotoğrafından model üret'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Örnek modeller',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < patterns.length; i++)
            PatternCard(
              pattern: patterns[i],
              isLiked: liked.contains(i),
              onLikeTap: () => onLikeTap(i),
            ),
        ],
      ),
    );
  }
}
