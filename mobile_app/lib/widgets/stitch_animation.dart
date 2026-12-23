import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/stitch_steps.dart';

/// Animasyonu isteyince açan düğme.
class StitchHowTo extends StatefulWidget {
  const StitchHowTo({super.key, required this.type, this.base = 'sc'});

  final String type;
  final String base;

  @override
  State<StitchHowTo> createState() => _StitchHowToState();
}

class _StitchHowToState extends State<StitchHowTo> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton.icon(
          onPressed: () => setState(() => _open = !_open),
          icon: Icon(_open ? Icons.close : Icons.play_circle_outline),
          label: Text(_open ? 'Kapat' : 'Nasıl yapılır?'),
        ),
        if (_open) ...[
          const SizedBox(height: 12),
          StitchAnimation(type: widget.type, base: widget.base),
        ],
      ],
    );
  }
}

/// İlmeğin yapılışını adım adım oynatır; her adım bir kez oynar ve bekler.
class StitchAnimation extends StatefulWidget {
  const StitchAnimation({super.key, required this.type, this.base = 'sc'});

  final String type;
  final String base;

  @override
  State<StitchAnimation> createState() => _StitchAnimationState();
}

class _StitchAnimationState extends State<StitchAnimation>
    with SingleTickerProviderStateMixin {
  late final _steps = stitchSteps(widget.type, base: widget.base);
  late final _frames = _buildFrames(_steps, widget.type, widget.base);
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..forward();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _play(int index) {
    setState(() => _index = index);
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_index];
    final theme = Theme.of(context);
    final isLast = _index == _steps.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: AspectRatio(
                aspectRatio: _scene.aspectRatio,
                child: CustomPaint(
                  painter: _StepPainter(
                    step: step,
                    before: _frames[_index],
                    after: _frames[_index + 1],
                    isChain: widget.type == 'ch',
                    progress: _controller,
                    yarn: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Adım ${_index + 1} / ${_steps.length}',
          style: theme.textTheme.labelLarge,
        ),
        Text(step.text),
        Text(
          'Tığda ${step.loops} ilmek var.',
          style: theme.textTheme.bodySmall,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.skip_previous),
              tooltip: 'Önceki adım',
              onPressed: _index == 0 ? null : () => _play(_index - 1),
            ),
            IconButton(
              icon: const Icon(Icons.replay),
              tooltip: 'Adımı tekrar oynat',
              onPressed: () => _play(_index),
            ),
            IconButton(
              icon: Icon(isLast ? Icons.first_page : Icons.skip_next),
              tooltip: isLast ? 'Baştan başla' : 'Sonraki adım',
              onPressed: () => _play(isLast ? 0 : _index + 1),
            ),
          ],
        ),
      ],
    );
  }
}

// Çizim 320x235'lik bir sahnede hesaplanır, ekrana sığacak kadar büyütülür.
// Örgüye önden ve biraz yukarıdan bakılır: arkada kalan şey daha yukarıdadır.
const _scene = Size(320, 235);
const _baseY = 156.0;
const _gap = 44.0;
const _topWidth = 56.0;
const _firstX = 150.0;
const _restX = 104.0;
const _restAngle = 0.12;
// Batarken sap öne ve aşağı, uç arkaya ve yukarı bakar.
const _insertAngle = -0.9;
const _insertDepth = 66.0;
const _throat = 13.0;
const _loopHeight = 15.0;
const _newYarn = Color(0xFFEF8A17);
const _fabric = Color(0xFFB9A5B0);
const _fabricBody = Color(0xFFDCCFD6);
const _fabricBack = Color(0xFFF1EAEE);
const _targetColor = Color(0xFF1F9E8F);
const _metal = Color(0xFF78828C);

/// Tığın ön yüzden girdiği yer, V'nin hemen altı.
Offset _hole(double x) => Offset(x, _baseY + 10);

double _targetX(int target) => _firstX - _gap * target;

/// Tığdaki [index]. ilmeğin yeri; en yeni ilmek uca en yakın olandır.
double _slot(int index) => 34 + 18.0 * index;

/// Batırılan ilmekten geçen ipin örgünün arkasında kaldığı yer.
Offset _behind(double x) => Offset(x, _baseY - 4);

/// Tığdaki bir ilmek.
class _Loop {
  const _Loop(this.anchor, {this.behind, this.onHook = false});

  // Örgüye bağlandığı yer; tığa dolanan ip bağlı değildir.
  final Offset? anchor;
  // İpin bu ilmek için uğradığı yerler: önce örgünün arkası, sonra tığ.
  final Offset? behind;
  final bool onHook;
}

/// Örgüde bitmiş bir ilmek: alttaki [feet] ilmeklerinden [top]'a uzanır.
class _Post {
  const _Post(this.type, this.feet, this.top);

  final String type;
  final List<double> feet;
  final Offset top;
}

/// Bir adımın başındaki ya da sonundaki durum.
class _Frame {
  const _Frame(this.loops, this.posts);

  // En yeni ilmek baştadır; sondaki, son biten ilmekten çıkan ilmektir.
  final List<_Loop> loops;
  final List<_Post> posts;
}

double _postHeight(String type) => switch (type) {
  'hdc' => 42,
  'dc' => 58,
  'tr' => 74,
  _ => 28,
};

Offset _chain(int index) => Offset(190 - 27.0 * index, 136);

List<_Frame> _buildFrames(List<StitchStep> steps, String type, String base) {
  final isChain = type == 'ch';
  final body = type == 'inc' || type == 'dec' ? base : type;
  final height = _postHeight(body);
  final first = isChain
      ? _Post('ch', const [], _chain(0))
      : _Post(body, const [
          _firstX + _gap,
        ], Offset(_firstX + _gap, _baseY - height));

  Offset anchor(_Post post) =>
      isChain ? post.top - const Offset(12, 0) : post.top;

  var frame = _Frame([_Loop(anchor(first))], [first]);
  final frames = [frame];
  var target = 0;
  final used = <double>[];

  for (final step in steps) {
    final loops = [...frame.loops];
    var posts = frame.posts;
    switch (step.action) {
      case StitchAction.yarnOver:
        loops.insert(0, const _Loop(null, onHook: true));
      case StitchAction.insert:
        target = step.target;
        used.add(_targetX(target));
      case StitchAction.pullUp:
        final x = _targetX(target);
        loops.insert(0, _Loop(_hole(x), behind: _behind(x)));
      case StitchAction.pullThrough:
        loops.removeRange(0, step.count);
        if (step.finishes) {
          final feet = [...used];
          used.clear();
          // Artışın iki ilmeği aynı yerden çıkıp V gibi iki yana yatar.
          final lean = type != 'inc'
              ? 0.0
              : posts.length > 1
              ? 18.0
              : -12.0;
          final x = isChain || feet.isEmpty
              ? 0.0
              : feet.reduce((a, b) => a + b) / feet.length - lean;
          final post = isChain
              ? _Post('ch', const [], _chain(posts.length))
              : _Post(body, feet, Offset(x, _baseY - height));
          posts = [...posts, post];
          loops.insert(0, _Loop(anchor(post)));
        } else {
          final x = _targetX(target);
          loops.insert(0, _Loop(_hole(x), behind: _behind(x), onHook: true));
        }
    }
    frame = _Frame(loops, posts);
    frames.add(frame);
  }
  return frames;
}

class _StepPainter extends CustomPainter {
  _StepPainter({
    required this.step,
    required this.before,
    required this.after,
    required this.isChain,
    required this.progress,
    required this.yarn,
  }) : super(repaint: progress);

  final StitchStep step;
  final _Frame before;
  final _Frame after;
  final bool isChain;
  final Animation<double> progress;
  final Color yarn;

  static Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  /// Bükümlü ip: koyu kenar, ana renk ve üstünde çapraz büküm çizgileri.
  static void _strand(Canvas canvas, Path path, Color color, double width) {
    if (color.a == 0) return;
    Color shade(Color to, double amount) =>
        Color.lerp(color, to.withValues(alpha: color.a), amount)!;
    canvas.drawPath(path, _line(shade(Colors.black, 0.35), width + 1.6));
    canvas.drawPath(path, _line(color, width));
    final twist = _line(shade(Colors.white, 0.45), 1);
    for (final metric in path.computeMetrics()) {
      for (var at = 3.0; at < metric.length - 1; at += 5) {
        final tangent = metric.getTangentForOffset(at)!;
        final along = tangent.vector * (width * 0.3);
        final across = Offset(-along.dy, along.dx);
        canvas.drawLine(
          tangent.position - along - across,
          tangent.position + along + across,
          twist,
        );
      }
    }
  }

  static Path _straight(Offset from, Offset to) => Path()
    ..moveTo(from.dx, from.dy)
    ..lineTo(to.dx, to.dy);

  /// [t]'nin [from]-[to] arasındaki kısmını 0-1 yapar.
  static double _part(double t, double from, double to) =>
      Curves.easeInOut.transform(((t - from) / (to - from)).clamp(0, 1));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _scene.width);
    canvas.clipRect(Offset.zero & _scene);

    final t = progress.value;
    final action = step.action;
    // Önce ip tığa dolanır, sonra tığ hareket eder.
    final wrap = action == StitchAction.insert ? 0.0 : _part(t, 0.05, 0.45);
    final move = action == StitchAction.insert
        ? _part(t, 0.1, 0.9)
        : _part(t, 0.5, 0.95);

    final inserted = switch (action) {
      StitchAction.insert => move,
      StitchAction.pullUp => 1 - move,
      _ => 0.0,
    };
    final x = _targetX(step.target);
    // Önce uç örgünün önüne gelir, sonra V'nin altından arkaya itilir.
    final approach = _part(inserted, 0, 0.55);
    final push = _part(inserted, 0.55, 1);
    final angle = _restAngle + (_insertAngle - _restAngle) * approach;
    final forward = -Offset(math.cos(_insertAngle), -math.sin(_insertAngle));
    // Tığ, ilmeğin boyundan fazla yükselmez; yoksa ilmek gevşek kalır.
    final height = isChain ? 28.0 : _postHeight(before.posts.first.type);
    final rest = Offset(_restX, _baseY - height - 20);
    final head =
        Offset.lerp(rest, _hole(x), approach)! +
        forward * (_insertDepth * push);

    Offset onHook(double along, double across) =>
        head +
        Offset(
          along * math.cos(angle) + across * math.sin(angle),
          -along * math.sin(angle) + across * math.cos(angle),
        );

    final wrapAt = _throat + (_slot(0) - _throat) * move;
    final wrapBottom = onHook(wrapAt, _loopHeight);
    final removed = action == StitchAction.pullThrough ? step.count : 0;
    final added = action == StitchAction.insert ? 0 : 1;

    // İlmeğin tığ üzerindeki yeri. Batarken ilmekler sapta geride kalır,
    // içinden geçilen ilmek yeni ipin üstünden kayıp uçtan düşer.
    double along(int i) {
      final from = _slot(i);
      final to = i < removed ? -10.0 : _slot(i - removed + added);
      return from + (to - from) * move + (i < removed ? 0 : 44 * push);
    }

    // İp hiç kopmaz: son biten ilmekten çıkar, tığdaki ilmeklerden geçer,
    // yumağa gider. Kesimler: (nereden, nereye, örgünün önünde mi).
    final finishing = step.finishes ? 1 - _part(t, 0.75, 1) : 1.0;
    final trail = <(Offset, Offset, bool)>[];
    var last = before.loops.last.anchor!;
    void go(Offset to, {bool front = false}) {
      trail.add((last, to, front));
      last = to;
    }

    for (var i = before.loops.length - 2; i >= 0; i--) {
      final loop = before.loops[i];
      if (loop.behind != null) go(loop.behind!);
      if (loop.onHook) {
        final bottom = onHook(along(i), _loopHeight);
        // Tığdan düşen dolama gerilip düzleşir.
        go(
          i < removed
              ? Offset.lerp(bottom, last, _part(t, 0.55, 0.9))!
              : bottom,
          front: true,
        );
      }
    }
    // Tığ örgünün önüne inince dolanan ip üst kenardan arkaya aşar.
    if (before.loops.first.onHook && approach > 0) {
      go(
        Offset.lerp(last, Offset(x - 30, _baseY - 12), approach)!,
        front: true,
      );
    }
    final caught = Offset.lerp(last, wrapBottom, _part(t, 0, 0.3))!;
    final yarnEnd = switch (action) {
      StitchAction.insert => last,
      StitchAction.yarnOver => caught,
      StitchAction.pullUp => Offset.lerp(caught, _behind(x), 1 - push)!,
      StitchAction.pullThrough =>
        step.finishes
            ? Offset.lerp(caught, after.loops.first.anchor, move)!
            : caught,
    };

    void drawTrail({required bool front}) {
      for (final (from, to, inFront) in trail) {
        if (inFront == front) {
          _strand(
            canvas,
            _straight(from, to),
            yarn.withValues(alpha: finishing),
            4,
          );
        }
      }
    }

    drawTrail(front: false);
    _strand(
      canvas,
      _straight(last, yarnEnd),
      _newYarn.withValues(alpha: finishing),
      4,
    );
    _strand(
      canvas,
      Path()
        ..moveTo(-5, 100)
        ..quadraticBezierTo(
          yarnEnd.dx * 0.6,
          (yarnEnd.dy + 8).clamp(100, _baseY - 12),
          yarnEnd.dx,
          yarnEnd.dy,
        ),
      _newYarn,
      4,
    );

    // Örgünün ön yüzü ve üst kenarı.
    if (!isChain) {
      canvas.drawRect(
        const Rect.fromLTRB(0, _baseY, 320, 235),
        Paint()..color = _fabricBack,
      );
      for (var i = -4; i <= 4; i++) {
        for (var row = 2; row >= 0; row--) {
          _body(canvas, Offset(_targetX(i), _baseY + 8 + 28.0 * row));
        }
      }
      for (var i = 4; i >= -4; i--) {
        final isTarget = i == step.target && inserted > 0;
        _topV(
          canvas,
          Offset(_targetX(i), _baseY),
          isTarget ? _targetColor : _fabric,
          _topWidth,
        );
      }
    }
    for (final post in before.posts) {
      _post(canvas, post, 1);
    }
    if (after.posts.length > before.posts.length) {
      _post(canvas, after.posts.last, _part(t, 0.75, 1));
    }

    drawTrail(front: true);

    // Tığdaki ilmekler: (tığ üzerindeki yeri, bağlandığı yer, görünürlük).
    final loops = <(double, Offset?, double)>[];
    for (var i = 0; i < before.loops.length; i++) {
      loops.add((
        along(i),
        before.loops[i].anchor,
        i < removed ? 1 - _part(t, 0.8, 0.95) : 1,
      ));
    }
    for (final (along, anchor, opacity) in loops) {
      if (anchor != null && opacity > 0) {
        _legs(
          canvas,
          onHook(along - 4, _loopHeight - 2),
          onHook(along + 4, _loopHeight - 2),
          anchor,
          yarn.withValues(alpha: opacity),
        );
      }
    }

    final newest = after.loops.first.anchor;
    // Yeni ilmek, uç örgünün önüne çıkana kadar arkadadır.
    if (added == 1 && newest != null && move > 0 && push == 0) {
      _legs(
        canvas,
        onHook(wrapAt - 4, _loopHeight - 2),
        onHook(wrapAt + 4, _loopHeight - 2),
        action == StitchAction.pullThrough && step.finishes
            ? Offset.lerp(wrapBottom, newest, move)!
            : newest,
        _newYarn,
      );
    }

    // İlmeğin arka yarısı tığın arkasında, ön yarısı önündedir.
    canvas.save();
    canvas.translate(head.dx, head.dy);
    canvas.rotate(-angle);
    for (final (along, _, opacity) in loops) {
      _loop(canvas, along, yarn.withValues(alpha: opacity), 1, front: false);
    }
    _loop(canvas, wrapAt, _newYarn, wrap, front: false);
    _hook(canvas);
    for (final (along, _, opacity) in loops) {
      _loop(canvas, along, yarn.withValues(alpha: opacity), 1, front: true);
    }
    _loop(canvas, wrapAt, _newYarn, wrap, front: true);
    canvas.restore();

    // Tığ, V'nin iki kolunun da altından geçip arkaya çıkar.
    if (push > 0) _topV(canvas, Offset(x, _baseY), _targetColor, _topWidth);
  }

  /// İlmeğin üstten görünen yan yatmış V'si; ucu sağda, açık yanı örme
  /// yönündedir. Yan yana gelince örgü gibi iç içe geçer.
  void _topV(
    Canvas canvas,
    Offset center,
    Color color,
    double width, {
    double open = 0.13,
  }) {
    final tip = center + Offset(width * 0.5, 0);
    for (final side in [-1, 1]) {
      _strand(
        canvas,
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..quadraticBezierTo(
            center.dx + width * 0.05,
            center.dy + side * width * open * 0.8,
            center.dx - width * 0.42,
            center.dy + side * width * open,
          ),
        color,
        width * 0.14,
      );
    }
  }

  /// Önceki sıralardan bir ilmeğin ön yüzü.
  void _body(Canvas canvas, Offset top) {
    final foot = top + const Offset(0, 26);
    for (final side in [-1.0, 1.0]) {
      _strand(
        canvas,
        _straight(foot + Offset(side * 2, 0), top + Offset(side * 15, 2)),
        _fabricBody,
        8,
      );
    }
  }

  /// Tığdaki ilmeğin örgüye inen iki kolu.
  void _legs(Canvas canvas, Offset a, Offset b, Offset anchor, Color color) {
    _strand(canvas, _straight(a, anchor), color, 4);
    _strand(canvas, _straight(b, anchor), color, 4);
  }

  void _loop(
    Canvas canvas,
    double along,
    Color color,
    double wrap, {
    required bool front,
  }) {
    final sweep = front ? math.min(wrap * 2, 1.0) : math.max(wrap * 2 - 1, 0.0);
    if (sweep == 0) return;
    _strand(
      canvas,
      Path()..addArc(
        Rect.fromCenter(
          center: Offset(along, 0),
          width: 11,
          height: _loopHeight * 2,
        ),
        front ? -math.pi / 2 : math.pi / 2,
        math.pi * sweep,
      ),
      color,
      4,
    );
  }

  void _hook(Canvas canvas) {
    canvas.drawLine(
      const Offset(26, 0),
      const Offset(300, 0),
      _line(_metal, 10),
    );
    canvas.drawPath(
      Path()
        ..moveTo(26, -5)
        ..lineTo(4, -5)
        ..quadraticBezierTo(-6, -4, -5, 1)
        ..quadraticBezierTo(-2, 6, 7, 7)
        ..lineTo(5, 1)
        ..lineTo(20, 1)
        ..lineTo(26, 5)
        ..close(),
      Paint()..color = _metal,
    );
  }

  void _post(Canvas canvas, _Post post, double opacity) {
    if (opacity == 0) return;
    final color = yarn.withValues(alpha: opacity);
    if (post.type == 'ch') {
      _topV(canvas, post.top, color, 40, open: 0.22);
      return;
    }
    for (final foot in post.feet) {
      final bottom = Offset(foot, _baseY + 6);
      final way = post.top - bottom;
      final side = Offset(-way.dy, way.dx) / way.distance;
      // Sık ilmeğin gövdesi V gibi açılır, uzun ilmeklerinki düz iner.
      final spread = post.type == 'sc' ? 1.5 : 3.5;
      for (final s in [-1.0, 1.0]) {
        _strand(
          canvas,
          _straight(
            bottom + side * (s * spread),
            post.top + side * (s * (post.type == 'sc' ? 7 : 3.5)),
          ),
          color,
          5,
        );
      }
      final bars = switch (post.type) {
        'dc' => [0.5],
        'tr' => [0.35, 0.65],
        _ => <double>[],
      };
      for (final at in bars) {
        final center = bottom + way * at;
        _strand(
          canvas,
          _straight(
            center - side * 7 + const Offset(0, 4),
            center + side * 7 - const Offset(0, 4),
          ),
          color,
          4,
        );
      }
    }
    _topV(canvas, post.top, color, 40);
  }

  @override
  bool shouldRepaint(_StepPainter old) => old.step != step || old.yarn != yarn;
}
