import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Metal tones. Gold is a material, not a theme colour, so it stays the same
/// in light and dark mode.
const _goldLight = Color(0xFFFBE9A6);
const _goldMid = Color(0xFFE0B13A);
const _goldDeep = Color(0xFF9C6F10);

enum CoinStyle {
  /// سکه امامی: milled rim, double ring and an eight-point star.
  emami,

  /// Other coins: milled rim, single ring and a small centre dot.
  plain,
}

/// A hand-painted gold coin. [CoinStyle.emami] is the dedicated icon of
/// سکه امامی, so it can be told apart from the other coins at a glance.
class CoinBadge extends StatelessWidget {
  final double size;
  final CoinStyle style;

  const CoinBadge({super.key, required this.size, this.style = CoinStyle.plain});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _CoinPainter(style)),
    );
  }
}

class _CoinPainter extends CustomPainter {
  final CoinStyle style;

  const _CoinPainter(this.style);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;

    // Soft drop shadow so the coin sits on the card.
    canvas.drawCircle(
      c.translate(0, r * 0.08),
      r * 0.96,
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.12),
    );

    // Body.
    final body = Rect.fromCircle(center: c, radius: r * 0.96);
    canvas.drawCircle(
      c,
      r * 0.96,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_goldLight, _goldMid, _goldDeep],
          stops: [0.0, 0.5, 1.0],
        ).createShader(body),
    );

    // Milled rim: short ticks around the edge.
    const ticks = 44;
    final rim = Paint()
      ..color = _goldDeep.withValues(alpha: 0.55)
      ..strokeWidth = math.max(0.8, r * 0.035)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < ticks; i++) {
      final a = i * 2 * math.pi / ticks;
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + dir * (r * 0.84), c + dir * (r * 0.93), rim);
    }

    // Inner ring(s).
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.9, r * 0.05)
      ..color = _goldDeep.withValues(alpha: 0.7);
    canvas.drawCircle(c, r * 0.74, ring);
    if (style == CoinStyle.emami) {
      canvas.drawCircle(
        c,
        r * 0.62,
        ring..color = _goldLight.withValues(alpha: 0.75),
      );
    }

    // Centre mark.
    if (style == CoinStyle.emami) {
      final star = Path();
      const points = 8;
      final outer = r * 0.5;
      final inner = r * 0.22;
      for (var i = 0; i < points * 2; i++) {
        final a = -math.pi / 2 + i * math.pi / points;
        final rad = i.isEven ? outer : inner;
        final p = c + Offset(math.cos(a), math.sin(a)) * rad;
        i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
      }
      star.close();
      canvas.drawPath(
        star.shift(Offset(0, r * 0.025)),
        Paint()..color = _goldDeep.withValues(alpha: 0.45),
      );
      canvas.drawPath(
        star,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF4C7), _goldMid],
          ).createShader(Rect.fromCircle(center: c, radius: outer)),
      );
      canvas.drawCircle(c, r * 0.1, Paint()..color = _goldDeep);
    } else {
      canvas.drawCircle(
        c,
        r * 0.2,
        Paint()..color = _goldDeep.withValues(alpha: 0.65),
      );
      canvas.drawCircle(
        c.translate(-r * 0.04, -r * 0.04),
        r * 0.14,
        Paint()..color = _goldLight.withValues(alpha: 0.8),
      );
    }

    // Highlight arc.
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.86),
      math.pi * 1.05,
      math.pi * 0.35,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * 0.07
        ..color = Colors.white.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(_CoinPainter old) => old.style != style;
}

/// A small painted gold bar for طلا / مثقال rows.
class GoldBarBadge extends StatelessWidget {
  final double size;

  const GoldBarBadge({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: const _BarPainter()),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final top = Rect.fromLTWH(w * 0.1, h * 0.3, w * 0.8, h * 0.4);

    // Trapezoid bar: narrower on top, wider at the base.
    final path = Path()
      ..moveTo(w * 0.26, top.top)
      ..lineTo(w * 0.74, top.top)
      ..lineTo(w * 0.92, top.bottom)
      ..lineTo(w * 0.08, top.bottom)
      ..close();

    canvas.drawPath(
      path.shift(Offset(0, h * 0.04)),
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.04),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_goldLight, _goldMid, _goldDeep],
        ).createShader(top),
    );
    // Top face.
    final face = Path()
      ..moveTo(w * 0.26, top.top)
      ..lineTo(w * 0.74, top.top)
      ..lineTo(w * 0.8, top.top + h * 0.1)
      ..lineTo(w * 0.2, top.top + h * 0.1)
      ..close();
    canvas.drawPath(
      face,
      Paint()..color = Colors.white.withValues(alpha: 0.4),
    );
  }

  @override
  bool shouldRepaint(_BarPainter old) => false;
}
