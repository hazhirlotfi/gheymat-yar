import 'package:flutter/material.dart';

import '../../core/product.dart';
import '../../core/theme.dart';
import 'rates.dart';

/// Pure gold in one تمام‌سکه, expressed in 18-karat grams:
/// 8.133 g of 900 gold = 8.133 * 900 / 750.
const _fullCoinGrams18 = 9.76;

double? _fraction(Rate coin) => switch (coin.liveKey) {
  'EMAMI' || 'BAHAR' => 1.0,
  'NIM' => 0.5,
  'ROB' => 0.25,
  _ => null,
};

/// Approximate bubble (حباب) of a coin against 18-karat gold, ignoring
/// making charges and tax.
({int intrinsic, int bubble, double percent})? coinBubble(Rate coin, Rate gold18) {
  final f = _fraction(coin);
  if (f == null) return null;
  final intrinsic = (gold18.price * _fullCoinGrams18 * f).round();
  final bubble = coin.price - intrinsic;
  return (intrinsic: intrinsic, bubble: bubble, percent: bubble / intrinsic * 100);
}

class GoldBubbleCard extends StatelessWidget {
  final Rate coin;
  final Rate gold18;

  const GoldBubbleCard({super.key, required this.coin, required this.gold18});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final b = coinBubble(coin, gold18);
    if (b == null) return const SizedBox.shrink();

    final positive = b.bubble >= 0;
    final color = positive ? pal.profit : pal.loss;
    final pct = faDigits(b.percent.abs().toStringAsFixed(1)).replaceAll('.', '٫');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: pal.shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'حباب ${coin.name}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: pal.ink,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${positive ? '+' : '−'}$pct٪',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _Line(
            label: 'قیمت بازار',
            value: '${formatPrice(coin.price)} $moneyUnit',
          ),
          const SizedBox(height: 8),
          _Line(
            label: 'ارزش طلای داخل سکه',
            value: '${formatPrice(b.intrinsic)} $moneyUnit',
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: pal.border),
          const SizedBox(height: 8),
          _Line(
            label: positive ? 'حباب' : 'حباب منفی',
            value: '${formatPrice(b.bubble.abs())} $moneyUnit',
            valueColor: color,
            bold: true,
          ),
          const SizedBox(height: 12),
          Text(
            'تقریبی: بر پایه قیمت طلای ۱۸ عیار، بدون اجرت و مالیات.',
            style: TextStyle(fontSize: 11, color: pal.muted),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  const _Line({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Row(
      children: [
        Text(label, style: TextStyle(fontSize: 12.5, color: pal.muted)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
            color: valueColor ?? pal.ink,
          ),
        ),
      ],
    );
  }
}
