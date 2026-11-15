import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'rates.dart';

enum ChartRange {
  day('۱ روز', 48),
  week('۱ هفته', 56),
  month('۱ ماه', 60),
  year('۱ سال', 72);

  final String label;
  final int points;

  const ChartRange(this.label, this.points);
}

int _seed(String text) {
  var h = 17;
  for (final c in text.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

/// SAMPLE history: a repeatable random walk that starts at a plausible past
/// price and ends exactly at today's price. Real history arrives once the
/// rates server stores prices over time.
List<double> sampleSeries(Rate rate, ChartRange range) {
  final rnd = math.Random(_seed('${rate.id}-${range.name}'));
  final end = rate.price.toDouble();
  final vol = rate.isCrypto ? 0.03 : (rate.isCoin || rate.isGoldBar ? 0.008 : 0.004);

  // Total move over the range (percent, as a fraction).
  final scale = switch (range) {
    ChartRange.day => 1.0,
    ChartRange.week => 2.2,
    ChartRange.month => 4.0,
    ChartRange.year => 9.0,
  };
  final move = range == ChartRange.day && rate.change != null
      ? rate.change! / 100
      : (rnd.nextDouble() * 2 - 1) * vol * scale;
  final start = end / (1 + move);

  final n = range.points;
  final walk = <double>[0];
  for (var i = 1; i < n; i++) {
    walk.add(walk.last + (rnd.nextDouble() * 2 - 1));
  }
  final last = walk.last;
  return [
    for (var i = 0; i < n; i++)
      () {
        final t = i / (n - 1);
        final bridge = walk[i] - t * last;
        final base = start + (end - start) * t;
        return base * (1 + bridge * vol * 0.55);
      }(),
  ];
}

/// Line chart with a soft area fill. Drag a finger across it to read values.
class RateChart extends StatefulWidget {
  final List<double> values;
  final bool up;
  final ValueChanged<int?> onScrub;

  const RateChart({
    super.key,
    required this.values,
    required this.up,
    required this.onScrub,
  });

  @override
  State<RateChart> createState() => _RateChartState();
}

class _RateChartState extends State<RateChart> {
  int? index;

  void _update(Offset local, double width) {
    final n = widget.values.length;
    final i = ((local.dx / width) * (n - 1)).round().clamp(0, n - 1);
    if (i == index) return;
    setState(() => index = i);
    widget.onScrub(i);
  }

  void _end() {
    if (index == null) return;
    setState(() => index = null);
    widget.onScrub(null);
  }

  @override
  void didUpdateWidget(RateChart old) {
    super.didUpdateWidget(old);
    if (old.values != widget.values) index = null;
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final color = widget.up ? pal.profit : pal.loss;
    return LayoutBuilder(
      builder: (context, box) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (d) => _update(d.localPosition, box.maxWidth),
          onHorizontalDragUpdate: (d) => _update(d.localPosition, box.maxWidth),
          onHorizontalDragEnd: (_) => _end(),
          onHorizontalDragCancel: _end,
          onTapDown: (d) => _update(d.localPosition, box.maxWidth),
          onTapUp: (_) => _end(),
          onTapCancel: _end,
          child: CustomPaint(
            size: Size(box.maxWidth, box.maxHeight),
            painter: _ChartPainter(
              values: widget.values,
              color: color,
              grid: pal.border,
              dot: pal.bg,
              index: index,
            ),
          ),
        );
      },
    );
  }
}

class _ChartPainter extends CustomPainter {
  final List<double> values;
  final Color color;
  final Color grid;
  final Color dot;
  final int? index;

  _ChartPainter({
    required this.values,
    required this.color,
    required this.grid,
    required this.dot,
    required this.index,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    var lo = values.first, hi = values.first;
    for (final v in values) {
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    const top = 8.0;
    final bottom = size.height - 8;

    Offset pt(int i) => Offset(
      size.width * i / (values.length - 1),
      top + (bottom - top) * (1 - (values[i] - lo) / span),
    );

    // Three faint guide lines.
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var k = 0; k < 3; k++) {
      final y = top + (bottom - top) * k / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final line = Path()..moveTo(pt(0).dx, pt(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(pt(i).dx, pt(i).dy);
    }
    final area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );

    final i = index ?? values.length - 1;
    final p = pt(i);
    if (index != null) {
      canvas.drawLine(
        Offset(p.dx, 0),
        Offset(p.dx, size.height),
        Paint()
          ..color = color.withValues(alpha: 0.5)
          ..strokeWidth = 1,
      );
    }
    canvas.drawCircle(p, 6, Paint()..color = color.withValues(alpha: 0.25));
    canvas.drawCircle(p, 4, Paint()..color = color);
    canvas.drawCircle(
      p,
      4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = dot,
    );
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.values != values || old.color != color || old.index != index;
}
