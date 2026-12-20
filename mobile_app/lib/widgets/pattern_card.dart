import 'package:flutter/material.dart';

import '../models/pattern.dart';
import '../screens/row_tracker_page.dart';
import 'stitch_motif.dart';

class PatternCard extends StatelessWidget {
  const PatternCard({
    super.key,
    required this.pattern,
    required this.isLiked,
    required this.onLikeTap,
  });

  final CrochetPattern pattern;
  final bool isLiked;
  final VoidCallback onLikeTap;

  static const Map<String, String> _shapeNames = {
    'circle': 'Daire',
    'square': 'Kare',
    'rectangle': 'Dikdörtgen',
    'other': 'Diğer',
  };

  static const Map<String, String> _colorNamesTr = {
    'red': 'Kırmızı',
    'yellow': 'Sarı',
    'blue': 'Mavi',
    'green': 'Yeşil',
    'teal': 'Turkuaz',
    'pink': 'Pembe',
  };

  @override
  Widget build(BuildContext context) {
    final shapeText = _shapeNames[pattern.shape] ?? pattern.shape;

    final translatedColors = pattern.colors
        .map((color) => _colorNamesTr[color] ?? color)
        .toList();

    final colorsText = translatedColors.isNotEmpty
        ? " - ${translatedColors.join(', ')}"
        : "";

    final primary = Theme.of(context).colorScheme.primary;
    final photo = pattern.photoAsset;
    final title = "$shapeText$colorsText";

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                RowTrackerPage(pattern: pattern, title: title),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: photo != null
                  ? Image.asset(photo, fit: BoxFit.cover)
                  : Padding(
                      padding: const EdgeInsets.all(14),
                      child: FittedBox(
                        child: StitchMotif(
                          pattern: pattern,
                          color: primary,
                          size: 112,
                        ),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 2, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text('${pattern.rows.length} sıra'),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isLiked ? Icons.favorite : Icons.favorite_border,
                    ),
                    color: primary,
                    tooltip: isLiked ? 'Kaydedilenlerden çıkar' : 'Kaydet',
                    onPressed: onLikeTap,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Model kartlarını ekran genişliğine göre 2 veya daha fazla sütuna dizer.
class PatternGrid extends StatelessWidget {
  const PatternGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 230,
        mainAxisExtent: 210,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      children: children,
    );
  }
}
