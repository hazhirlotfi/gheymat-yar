import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/jalali.dart';
import '../../core/product.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'favorites.dart';
import 'gold_bubble.dart';
import 'live_rates.dart';
import 'rate_chart.dart';
import 'rate_widgets.dart';
import 'rates.dart';

class RateDetailsPage extends StatefulWidget {
  final Rate rate;
  final LiveSnapshot? live;

  const RateDetailsPage({super.key, required this.rate, this.live});

  @override
  State<RateDetailsPage> createState() => _RateDetailsPageState();
}

class _RateDetailsPageState extends State<RateDetailsPage> {
  ChartRange range = ChartRange.day;
  int? scrub;
  bool reversed = false;
  final amount = TextEditingController(text: '1');

  Rate get rate => widget.rate;

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  double? get usdPrice {
    final usd = fiatRates.first.applyLive(widget.live?.rates);
    return usd.price == 0 ? null : usd.price.toDouble();
  }

  /// Copies a ready-to-paste price line, e.g. for Telegram.
  Future<void> _copyPrice() async {
    final usd = usdPrice;
    final lines = [
      '${rate.name}: ${formatPrice(rate.price)} $moneyUnit',
      if (rate.isCrypto && usd != null) '≈ ${formatUsd(rate.price / usd)}',
      'قیمت‌یار · ${jalaliDate(DateTime.now())}',
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (!mounted) return;
    final m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(const SnackBar(content: Text('قیمت کپی شد')));
  }

  String _trim(double v) {
    var t = v.toStringAsFixed(4);
    if (t.contains('.')) t = t.replaceFirst(RegExp(r'\.?0+$'), '');
    return faDigits(t).replaceAll('.', '٫');
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final series = sampleSeries(rate, range);
    final first = series.first;
    final last = series.last;
    final up = last >= first;
    var hi = series.first, lo = series.first;
    for (final v in series) {
      if (v > hi) hi = v;
      if (v < lo) lo = v;
    }
    final rangeChange = (last - first) / first * 100;

    final shown = scrub == null ? last : series[scrub!];
    final shownChange = scrub == null ? rangeChange : (shown - first) / first * 100;
    final usd = usdPrice;
    final gold18 = goldRates.first.applyLive(widget.live?.rates);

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
                      rate.name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: pal.ink,
                      ),
                    ),
                  ),
                  CircleIconButton(
                    icon: Icons.content_copy_rounded,
                    onTap: _copyPrice,
                  ),
                  const SizedBox(width: 8),
                  ValueListenableBuilder<Set<String>>(
                    valueListenable: favorites,
                    builder: (context, set, _) {
                      final on = set.contains(rate.id);
                      return CircleIconButton(
                        icon: on ? Icons.star_rounded : Icons.star_outline_rounded,
                        color: on ? const Color(0xFFE0B13A) : null,
                        onTap: () => toggleFavorite(rate.id),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  RateBadge(rate: rate, size: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                formatPrice(shown.round()),
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: pal.primary,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                moneyUnit,
                                style: TextStyle(fontSize: 12, color: pal.muted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            ChangeChip(shownChange),
                            const SizedBox(width: 8),
                            Text(
                              '${rate.code} • ${rate.kind}',
                              style: TextStyle(fontSize: 11, color: pal.muted),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (rate.isCrypto && usd != null) ...[
                const SizedBox(height: 10),
                Text(
                  '≈ ${formatUsd(shown / usd)}',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: pal.muted,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                decoration: BoxDecoration(
                  color: pal.card,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: pal.shadow,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 190,
                      child: RateChart(
                        values: series,
                        up: up,
                        onScrub: (i) => setState(() => scrub = i),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SegmentedTabs(
                      labels: [for (final r in ChartRange.values) r.label],
                      index: range.index,
                      onChanged: (i) => setState(() {
                        range = ChartRange.values[i];
                        scrub = null;
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'نمودار نمونه است؛ تاریخچه واقعی بعد از ذخیره قیمت‌ها اضافه می‌شود.',
                style: TextStyle(fontSize: 11, color: pal.muted),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      label: 'بیشترین',
                      value: formatPrice(hi.round()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Stat(
                      label: 'کمترین',
                      value: formatPrice(lo.round()),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Stat(
                      label: 'تغییر ${range.label}',
                      value:
                          '${rangeChange >= 0 ? '+' : '−'}${faDigits(rangeChange.abs().toStringAsFixed(1)).replaceAll('.', '٫')}٪',
                      color: rangeChange >= 0 ? pal.profit : pal.loss,
                      ltr: true,
                    ),
                  ),
                ],
              ),
              if (rate.isCoin) ...[
                const SizedBox(height: 16),
                GoldBubbleCard(coin: rate, gold18: gold18),
              ],
              const SizedBox(height: 16),
              _Converter(
                rate: rate,
                controller: amount,
                reversed: reversed,
                onSwap: () => setState(() => reversed = !reversed),
                onChanged: () => setState(() {}),
                trim: _trim,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final bool ltr;

  const _Stat({
    required this.label,
    required this.value,
    this.color,
    this.ltr = false,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: pal.shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: pal.muted)),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              textDirection: ltr ? TextDirection.ltr : null,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: color ?? pal.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Converter extends StatelessWidget {
  final Rate rate;
  final TextEditingController controller;
  final bool reversed;
  final VoidCallback onSwap;
  final VoidCallback onChanged;
  final String Function(double) trim;

  const _Converter({
    required this.rate,
    required this.controller,
    required this.reversed,
    required this.onSwap,
    required this.onChanged,
    required this.trim,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final value = parseNumber(controller.text);
    final inUnit = reversed ? moneyUnit : rate.unit;
    final outUnit = reversed ? rate.unit : moneyUnit;

    String result;
    if (value == null) {
      result = '—';
    } else if (reversed) {
      // The typed amount is in the display unit (toman or rial).
      result = trim(value / (useRial.value ? 10 : 1) / rate.price);
    } else {
      result = formatPrice((value * rate.price).round());
    }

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
          Text(
            'مبدل',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: pal.ink,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: pal.bg,
              borderRadius: BorderRadius.circular(16),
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
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: pal.ink,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: '۰',
                    ),
                  ),
                ),
                Text(inUnit, style: TextStyle(fontSize: 13, color: pal.muted)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: GestureDetector(
                onTap: onSwap,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: pal.soft,
                  ),
                  child: Icon(Icons.swap_vert_rounded, color: pal.brand),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: pal.soft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      result,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: pal.brand,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(outUnit, style: TextStyle(fontSize: 13, color: pal.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
