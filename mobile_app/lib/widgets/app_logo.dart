import 'package:flutter/material.dart';

/// Uygulama logosu: fotoğraf çerçevesi içinde yumak.
///
/// Android ikonu (drawable/ic_launcher_foreground.xml) aynı çizimdir; biri
/// değişirse diğeri de değişmeli.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _LogoPainter(Theme.of(context).colorScheme.primary),
    );
  }
}

/// Logodaki yumak, çerçevesiz ve zeminsiz; ip ucu alttan taşar.
/// [stripeColor] sarım çizgilerinin rengidir, arkadaki zeminle aynı olmalı.
class YarnBall extends StatelessWidget {
  const YarnBall({super.key, required this.size, required this.stripeColor});

  final double size;
  final Color stripeColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _LogoPainter(stripeColor, ballOnly: true),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.background, {this.ballOnly = false});

  final Color background;
  final bool ballOnly;

  static const _ball = 27.0;

  @override
  void paint(Canvas canvas, Size size) {
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;

    if (ballOnly) {
      canvas.scale(size.width / (2 * _ball));
      canvas.translate(_ball, _ball);
    } else {
      // Çizim 120x120'lik alana göre.
      canvas.scale(size.width / 120);
      _paintFrame(canvas, line);
    }

    // Sarkan ip ucu.
    canvas.drawPath(
      Path()
        ..moveTo(6, 24)
        ..quadraticBezierTo(14, 36, 2, 38)
        ..quadraticBezierTo(-6, 39, -4, 46),
      line(Colors.white, 5),
    );

    canvas.drawCircle(Offset.zero, _ball, Paint()..color = Colors.white);
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: _ball)),
    );
    for (final (x1, y1, x2, y2, x3, y3) in const [
      (-28.0, -3.0, -8.0, -25.0, 19.0, -22.0),
      (-28.0, 7.0, -3.0, -18.0, 27.0, -12.0),
      (-26.0, 18.0, 1.0, -9.0, 29.0, -2.0),
      (-10.0, 8.0, -3.0, 18.0, -5.0, 29.0),
      (1.0, 2.0, 10.0, 15.0, 8.0, 28.0),
      (12.0, -2.0, 22.0, 9.0, 20.0, 22.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(x1, y1)
          ..quadraticBezierTo(x2, y2, x3, y3),
        line(background, 3.8),
      );
    }
  }

  void _paintFrame(Canvas canvas, Paint Function(Color, double) line) {
    canvas.drawRRect(
      RRect.fromLTRBR(0, 0, 120, 120, const Radius.circular(28)),
      Paint()..color = background,
    );

    final corner = Path()
      ..moveTo(-36, -18)
      ..lineTo(-36, -22)
      ..quadraticBezierTo(-36, -36, -22, -36)
      ..lineTo(-18, -36);
    canvas.translate(60, 60);
    for (final (x, y) in const [
      (1.0, 1.0),
      (-1.0, 1.0),
      (1.0, -1.0),
      (-1.0, -1.0),
    ]) {
      canvas.save();
      canvas.scale(x, y);
      canvas.drawPath(corner, line(const Color(0xFFF4A6C3), 6.5));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_LogoPainter old) =>
      old.background != background || old.ballOnly != ballOnly;
}
