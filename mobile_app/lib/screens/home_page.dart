import 'package:flutter/material.dart';

import '../models/pattern.dart';
import '../services/auth_service.dart';
import '../widgets/pattern_card.dart';
import '../widgets/stitch_motif.dart';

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
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('StitchPal')),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(32),
            ),
            child: ColoredBox(
              color: colors.primary,
              child: Stack(
                children: [
                  Positioned(
                    right: -90,
                    bottom: -60,
                    child: StitchMotif(
                      pattern: logoPattern,
                      color: colors.onPrimary.withValues(alpha: 0.22),
                      size: 260,
                    ),
                  ),
                  SafeArea(
                    top: false,
                    bottom: false,
                    minimum: const EdgeInsets.symmetric(horizontal: 16),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName == null ? 'Merhaba' : 'Merhaba, $userName',
                            style: TextStyle(
                              color: colors.onPrimary,
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tığ işi fotoğrafından model üret',
                            style: TextStyle(color: colors.onPrimary),
                          ),
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            onPressed: onCreateTap,
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.onPrimary,
                              foregroundColor: colors.primary,
                            ),
                            icon: const Icon(
                              Icons.add_photo_alternate_outlined,
                            ),
                            label: const Text('Yeni model oluştur'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                const Text(
                  'Örnek modeller',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                PatternGrid(
                  children: [
                    for (var i = 0; i < patterns.length; i++)
                      PatternCard(
                        pattern: patterns[i],
                        isLiked: liked.contains(i),
                        onLikeTap: () => onLikeTap(i),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
