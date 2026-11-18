import 'package:flutter/material.dart';

import '../../core/product.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'coin_badge.dart';
import 'favorites.dart';
import 'rates.dart';

/// Round icon button used in the currency headers.
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pal.card,
          boxShadow: pal.shadow,
        ),
        child: Icon(icon, color: color ?? pal.ink, size: 22),
      ),
    );
  }
}

/// One badge for every rate: coins and gold bars are painted, everything else
/// is a calm monochrome tile in the app's blue.
class RateBadge extends StatelessWidget {
  final Rate rate;
  final double size;

  const RateBadge({super.key, required this.rate, required this.size});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    if (rate.isCoin) {
      return CoinBadge(
        size: size,
        style: rate.liveKey == 'EMAMI' ? CoinStyle.emami : CoinStyle.plain,
      );
    }
    if (rate.isGoldBar) return GoldBarBadge(size: size);

    final icon = rate.icon;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: pal.soft,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: icon != null
          ? Icon(icon, size: size * 0.52, color: pal.brand)
          : Text(
              rate.label,
              style: TextStyle(
                fontSize: rate.label.length > 2 ? size * 0.26 : size * 0.42,
                fontWeight: FontWeight.w700,
                color: pal.brand,
              ),
            ),
    );
  }
}

/// Dollar price of a crypto rate, derived from the toman price.
String formatUsd(double usd) {
  String group(String digits) => digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '٬',
  );
  if (usd >= 100) {
    return '\$${faDigits(group(usd.round().toString()))}';
  }
  final text = usd.toStringAsFixed(usd >= 1 ? 2 : 4);
  return '\$${faDigits(text).replaceAll('.', '٫')}';
}

/// Parses user input that may contain Persian or Arabic digits.
double? parseNumber(String input) {
  const fa = '۰۱۲۳۴۵۶۷۸۹';
  const ar = '٠١٢٣٤٥٦٧٨٩';
  var s = input;
  for (var i = 0; i < 10; i++) {
    s = s.replaceAll(fa[i], '$i').replaceAll(ar[i], '$i');
  }
  s = s.replaceAll(RegExp(r'[٬,\s]'), '').replaceAll('٫', '.');
  return double.tryParse(s);
}

/// A tiny line used inside cards (no axes, no touch).
class Sparkline extends StatelessWidget {
  final List<double> values;
  final Color color;
  final double strokeWidth;

  const Sparkline({
    super.key,
    required this.values,
    required this.color,
    this.strokeWidth = 2,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _SparkPainter(values, color, strokeWidth),
    );
  }
}

class _SparkPainter extends CustomPainter {
  final List<double> values;
  final Color color;
  final double strokeWidth;

  _SparkPainter(this.values, this.color, this.strokeWidth);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    var lo = values.first, hi = values.first;
    for (final v in values) {
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    final pad = strokeWidth;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = pad + (size.height - 2 * pad) * (1 - (values[i] - lo) / span);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.values != values || old.color != color;
}

/// One rate as a tappable card: badge, name, price, change and a star.
class RateRow extends StatelessWidget {
  final Rate rate;
  final double? usdPrice;
  final VoidCallback onTap;

  const RateRow({required this.rate, required this.usdPrice, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final usd = usdPrice;
    return Container(
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: pal.shadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
            child: Row(
              children: [
                RateBadge(rate: rate, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rate.name,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: pal.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${rate.code} • ${rate.kind}',
                        style: TextStyle(fontSize: 11, color: pal.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 150),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      FlashOnChange(
                        value: rate.price,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${formatPrice(rate.price)} $moneyUnit',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: pal.ink,
                            ),
                          ),
                        ),
                      ),
                      if (usd != null && usd > 0)
                        Text(
                          '≈ ${formatUsd(rate.price / usd)}',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(fontSize: 11, color: pal.muted),
                        ),
                      const SizedBox(height: 4),
                      ChangeChip(rate.change),
                    ],
                  ),
                ),
                ValueListenableBuilder<Set<String>>(
                  valueListenable: favorites,
                  builder: (context, set, _) {
                    final on = set.contains(rate.id);
                    return IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => toggleFavorite(rate.id),
                      icon: Icon(
                        on ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 22,
                        color: on ? const Color(0xFFE0B13A) : pal.muted,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
