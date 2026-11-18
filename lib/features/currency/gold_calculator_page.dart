import 'package:flutter/material.dart';

import '../../core/product.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'coin_badge.dart';
import 'live_rates.dart';
import 'rate_widgets.dart';
import 'rates.dart';

/// Gold jewellery calculator: weight, purity, making charge, seller profit
/// and tax, using the 18-karat price of the day.
class GoldCalculatorPage extends StatefulWidget {
  final LiveSnapshot? live;

  const GoldCalculatorPage({super.key, this.live});

  @override
  State<GoldCalculatorPage> createState() => _GoldCalculatorPageState();
}

class _GoldCalculatorPageState extends State<GoldCalculatorPage> {
  static const purities = [18, 20, 21, 22, 24];

  final weight = TextEditingController(text: '1');
  final wage = TextEditingController(text: '15');
  final profit = TextEditingController(text: '7');
  final tax = TextEditingController(text: '10');
  int mode = 0; // 0 buying, 1 selling
  int purity = 0; // index into purities

  @override
  void dispose() {
    weight.dispose();
    wage.dispose();
    profit.dispose();
    tax.dispose();
    super.dispose();
  }

  double _num(TextEditingController c) => parseNumber(c.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final gold18 = goldRates.first.applyLive(widget.live?.rates);
    final karat = purities[purity];
    final perGram = gold18.price * karat / 18;

    final grams = _num(weight);
    final base = grams * perGram;
    final buying = mode == 0;
    final wageAmount = buying ? base * _num(wage) / 100 : 0.0;
    final profitAmount = buying ? (base + wageAmount) * _num(profit) / 100 : 0.0;
    final taxAmount = buying ? (wageAmount + profitAmount) * _num(tax) / 100 : 0.0;
    final total = base + wageAmount + profitAmount + taxAmount;

    String money(double v) => '${formatPrice(v.round())} $moneyUnit';

    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Row(
                children: [
                  CircleIconButton(
                    icon: Icons.chevron_right_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      'ماشین‌حساب طلا',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: pal.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
              const SizedBox(height: 20),
              SegmentedTabs(
                labels: const ['می‌خرم', 'می‌فروشم'],
                index: mode,
                onChanged: (i) => setState(() => mode = i),
              ),
              const SizedBox(height: 16),
              _Card(
                children: [
                  _Field(
                    label: 'وزن',
                    suffix: 'گرم',
                    controller: weight,
                    onChanged: () => setState(() {}),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'عیار',
                    style: TextStyle(fontSize: 12, color: pal.muted),
                  ),
                  const SizedBox(height: 8),
                  SortPills(
                    labels: [for (final k in purities) faDigits('$k')],
                    index: purity,
                    onChanged: (i) => setState(() => purity = i),
                  ),
                  if (buying) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _Field(
                            label: 'اجرت',
                            suffix: '٪',
                            controller: wage,
                            onChanged: () => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Field(
                            label: 'سود فروشنده',
                            suffix: '٪',
                            controller: profit,
                            onChanged: () => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Field(
                            label: 'مالیات',
                            suffix: '٪',
                            controller: tax,
                            onChanged: () => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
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
                        const GoldBarBadge(size: 34),
                        const SizedBox(width: 10),
                        Text(
                          buying ? 'مبلغ قابل پرداخت' : 'ارزش طلا',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: pal.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        money(total),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: pal.brand,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Divider(height: 1, color: pal.border),
                    const SizedBox(height: 12),
                    _Line('قیمت هر گرم ${faDigits('$karat')} عیار', money(perGram)),
                    const SizedBox(height: 8),
                    _Line('ارزش طلای خام', money(base)),
                    if (buying) ...[
                      const SizedBox(height: 8),
                      _Line('اجرت', money(wageAmount)),
                      const SizedBox(height: 8),
                      _Line('سود فروشنده', money(profitAmount)),
                      const SizedBox(height: 8),
                      _Line('مالیات', money(taxAmount)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'قیمت هر گرم ۱۸ عیار از نرخ ${widget.live == null ? 'نمونه' : widget.live!.cached ? 'ذخیره‌شده' : 'زندهٔ'} برنامه گرفته می‌شود و برای عیارهای دیگر به‌نسبت عیار حساب می‌شود. مالیات روی مجموع اجرت و سود محاسبه می‌شود. درصدها را مطابق فاکتور خودت تغییر بده؛ نتیجه تقریبی است.',
                style: TextStyle(fontSize: 11, height: 1.8, color: pal.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final List<Widget> children;

  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: pal.shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String suffix;
  final TextEditingController controller;
  final VoidCallback onChanged;

  const _Field({
    required this.label,
    required this.suffix,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: pal.muted)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: pal.bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: pal.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: (_) => onChanged(),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: pal.ink,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                    hintText: '۰',
                  ),
                ),
              ),
              Text(suffix, style: TextStyle(fontSize: 12, color: pal.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;

  const _Line(this.label, this.value);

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
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: pal.ink,
          ),
        ),
      ],
    );
  }
}
