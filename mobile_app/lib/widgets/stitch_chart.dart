import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/pattern.dart';
import '../models/stitches.dart';

/// Sıradaki sembolleri tekrarlarıyla birlikte tek tek açar.
List<String> _symbols(PatternRow row) => [
  for (var i = 0; i < row.repeat; i++)
    for (final s in row.stitches)
      for (var j = 0; j < s.count; j++) s.type,
];

int _width(String type) => stitchInfos[type]?.produces ?? 1;

/// Model bazen yüzlerce ilmek uydurabiliyor; öyle bir şema okunmaz.
bool canDrawChart(CrochetPattern pattern) =>
    pattern.rows.isNotEmpty &&
    pattern.rows.length <= 40 &&
    pattern.rows.every((r) {
      final count = r.repeat * r.stitches.fold(0, (sum, s) => sum + s.count);
      return count > 0 && count <= 200;
    });

bool isRoundChart(CrochetPattern pattern) =>
    pattern.shape == 'circle' || pattern.start == 'magic_ring';

/// Pattern'in sembollü şeması. Yuvarlak parça ortadan dışa, düz parça alttan
/// üste okunur. [current] sırası renkli, sonrakiler soluk çizilir.
class StitchChart extends StatelessWidget {
  const StitchChart({super.key, required this.pattern, required this.current});

  final CrochetPattern pattern;
  final int current;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Görsel şema, sıra ${current + 1}',
      child: CustomPaint(
        size: Size.infinite,
        painter: _ChartPainter(
          pattern: pattern,
          current: current,
          active: colors.primary,
          done: colors.onSurface,
          upcoming: colors.outlineVariant,
        ),
      ),
    );
  }
}

/// Açıklama listesinde tek bir sembol.
class StitchSymbol extends StatelessWidget {
  const StitchSymbol({super.key, required this.type});

  final String type;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(32),
    painter: _SymbolPainter(type, Theme.of(context).colorScheme.primary),
  );
}

class _SymbolPainter extends CustomPainter {
  const _SymbolPainter(this.type, this.color);

  final String type;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    _drawSymbol(canvas, type, size.width * 0.7, size.height * 0.8, color);
  }

  @override
  bool shouldRepaint(_SymbolPainter old) =>
      old.type != type || old.color != color;
}

/// Sembolü (0, 0) merkezli çizer; yukarısı örme yönüdür.
void _drawSymbol(Canvas canvas, String type, double w, double h, Color color) {
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = (math.min(w, h) / 9).clamp(0.6, 2.6);
  final x = w / 2;
  final y = h / 2;
  void line(double x1, double y1, double x2, double y2) =>
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);

  switch (type) {
    case 'ch':
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: w,
          height: math.min(h, w * 0.6),
        ),
        paint,
      );
    case 'sc':
      final a = math.min(x, y);
      line(-a, 0, a, 0);
      line(0, -a, 0, a);
    case 'inc':
      line(-x, -y, 0, y);
      line(x, -y, 0, y);
    case 'dec':
      line(-x, y, 0, -y);
      line(x, y, 0, -y);
    case 'hdc' || 'dc' || 'tr':
      final a = math.min(x, y * 0.7);
      line(-a, -y, a, -y);
      line(0, -y, 0, y);
      // Çizgi sayısı, tığa baştan kaç kez ip dolandığını gösterir.
      final bars = switch (type) {
        'dc' => [0.0],
        'tr' => [-y * 0.2, y * 0.25],
        _ => <double>[],
      };
      for (final b in bars) {
        line(-a * 0.6, b + a * 0.3, a * 0.6, b - a * 0.3);
      }
    default:
      canvas.drawCircle(Offset.zero, math.min(x, y) / 3, paint);
  }
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter({
    required this.pattern,
    required this.current,
    required this.active,
    required this.done,
    required this.upcoming,
  });

  final CrochetPattern pattern;
  final int current;
  final Color active;
  final Color done;
  final Color upcoming;

  Color _color(int row) => row == current
      ? active
      : row < current
      ? done
      : upcoming;

  void _number(Canvas canvas, int row, Offset center, double size) {
    final text = TextPainter(
      text: TextSpan(
        text: '${pattern.rows[row].no}',
        style: TextStyle(
          color: _color(row),
          fontSize: size,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
    text.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (isRoundChart(pattern)) {
      _paintRound(canvas, size);
    } else {
      _paintFlat(canvas, size);
    }
  }

  void _paintRound(Canvas canvas, Size size) {
    final rows = pattern.rows;
    final step = size.shortestSide / 2 / (rows.length + 0.7);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.drawCircle(
      Offset.zero,
      step * 0.3,
      Paint()
        ..color = done
        ..style = PaintingStyle.stroke
        ..strokeWidth = (step / 14).clamp(0.8, 2.6),
    );

    for (var r = 0; r < rows.length; r++) {
      final radius = step * (r + 1);
      final symbols = _symbols(rows[r]);
      final slots = symbols.fold(0, (sum, t) => sum + _width(t));
      // Sıranın başladığı yerde numara için boşluk kalır.
      final gap = 0.6 * step / radius;
      final slot = (2 * math.pi - gap) / slots;
      _number(canvas, r, Offset(0, -radius), step * 0.36);

      var used = 0;
      for (final type in symbols) {
        final width = _width(type);
        // Sağ elle örülünce tur saat yönünün tersine ilerler.
        final angle = -(gap / 2 + slot * (used + width / 2));
        used += width;
        canvas.save();
        canvas.rotate(angle);
        canvas.translate(0, -radius);
        _drawSymbol(
          canvas,
          type,
          math.min(slot * radius * width * 0.75, step * 0.7),
          step * 0.7,
          _color(r),
        );
        canvas.restore();
      }
    }
  }

  void _paintFlat(Canvas canvas, Size size) {
    final rows = pattern.rows.map(_symbols).toList();
    final slots = [
      for (final row in rows) row.fold(0, (sum, t) => sum + _width(t)),
    ];
    // İki yanda sıra numarası için birer hücre.
    final columns = slots.reduce(math.max) + 2;
    final cell = math.min(size.width / columns, size.height / rows.length);
    // Zincir soldan sağa örülür, ondan sonraki sıra sağdan başlar.
    final startsWithChain = rows.first.every((t) => t == 'ch');
    canvas.translate(size.width / 2, (size.height + cell * rows.length) / 2);

    for (var r = 0; r < rows.length; r++) {
      final y = -cell * (r + 0.5);
      final fromLeft = r.isEven == startsWithChain;
      final side = fromLeft ? 1 : -1;
      final start = -side * slots[r] * cell / 2;
      _number(canvas, r, Offset(start - side * cell * 0.5, y), cell * 0.45);

      var used = 0;
      for (final type in rows[r]) {
        final width = _width(type);
        canvas.save();
        canvas.translate(start + side * cell * (used + width / 2), y);
        used += width;
        _drawSymbol(canvas, type, cell * 0.7, cell * 0.7, _color(r));
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.pattern != pattern || old.current != current || old.active != active;
}
