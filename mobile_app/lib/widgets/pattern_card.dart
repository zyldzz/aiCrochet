import 'package:flutter/material.dart';

import '../models/pattern.dart';
import '../screens/row_tracker_page.dart';
import '../services/library.dart';
import 'stitch_motif.dart';

class PatternCard extends StatelessWidget {
  const PatternCard({
    super.key,
    required this.pattern,
    this.isLiked = false,
    this.onLikeTap,
    this.onDelete,
  });

  final CrochetPattern pattern;
  final bool isLiked;
  final VoidCallback? onLikeTap;
  // Verilirse kalp yerine silme düğmesi gösterilir.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => RowTrackerPage(pattern: pattern)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: PatternPhoto(pattern: pattern)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 2, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pattern.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${pattern.rows.length} sıra'
                          '${pattern.isStub ? ' - örnek sonuç' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: primary,
                      tooltip: 'Sil',
                      onPressed: onDelete,
                    )
                  else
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

/// Modelin fotoğrafı; fotoğraf yoksa veya açılamazsa ilmek motifi.
class PatternPhoto extends StatelessWidget {
  const PatternPhoto({super.key, required this.pattern});

  final CrochetPattern pattern;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final motif = Padding(
      padding: const EdgeInsets.all(14),
      child: FittedBox(
        child: StitchMotif(pattern: pattern, color: color, size: 112),
      ),
    );
    final asset = pattern.photoAsset;
    final url = pattern.photoUrl;
    if (asset != null) return Image.asset(asset, fit: BoxFit.cover);
    if (url != null) {
      return Image.network(
        url,
        headers: authHeaders,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => motif,
      );
    }
    return motif;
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
