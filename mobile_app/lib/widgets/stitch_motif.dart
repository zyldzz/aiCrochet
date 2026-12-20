import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/pattern.dart';

// Süsleme deseni: her turda 6 artan düz daire.
const logoPattern = CrochetPattern(
  shape: 'circle',
  colors: [],
  rows: [
    PatternRow(no: 1, stitches: [], total: 6),
    PatternRow(no: 2, stitches: [], total: 12),
    PatternRow(no: 3, stitches: [], total: 18),
    PatternRow(no: 4, stitches: [], total: 24),
  ],
);

/// Pattern'i küçük bir motif olarak çizer: her çizgi bir ilmek, her halka
/// (karede her satır) bir sıradır.
class StitchMotif extends StatelessWidget {
  const StitchMotif({
    super.key,
    required this.pattern,
    required this.color,
    required this.size,
  });

  final CrochetPattern pattern;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MotifPainter(pattern, color),
    );
  }
}

class _MotifPainter extends CustomPainter {
  const _MotifPainter(this.pattern, this.color);

  final CrochetPattern pattern;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = pattern.rows;
    if (rows.isEmpty) return;

    final isRound = pattern.shape == 'circle';
    final step = isRound
        ? size.width / 2 / (rows.length + 0.5)
        : size.height / rows.length;
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width / 28;

    if (isRound) canvas.translate(size.width / 2, size.height / 2);

    for (var r = 0; r < rows.length; r++) {
      final count = rows[r].total ?? 12;
      for (var s = 0; s < count; s++) {
        if (isRound) {
          final angle = 2 * math.pi * s / count - math.pi / 2;
          final direction = Offset(math.cos(angle), math.sin(angle));
          canvas.drawLine(
            direction * (step * (r + 0.7)),
            direction * (step * (r + 1.2)),
            paint,
          );
        } else {
          final x = size.width * (s + 0.5) / count;
          canvas.drawLine(
            Offset(x, step * (r + 0.25)),
            Offset(x, step * (r + 0.75)),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_MotifPainter old) =>
      old.pattern != pattern || old.color != color;
}
