import 'package:flutter/material.dart';

import '../../core/product.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'live_rates.dart';
import 'rate_widgets.dart';
import 'rates.dart';

/// Converts between any two currencies, gold items or toman.
/// A null rate stands for the money unit (toman or rial).
class ConverterPage extends StatefulWidget {
  final LiveSnapshot? live;
  final Rate? initialFrom;

  const ConverterPage({super.key, this.live, this.initialFrom});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final amount = TextEditingController(text: '1');
  late Rate? from = widget.initialFrom ?? fiatRates.first;
  Rate? to; // null = toman / rial

  List<Rate> get all => [
    for (final r in allRates) r.applyLive(widget.live?.rates),
  ];

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  /// Price of one unit in toman. The money unit itself is 1 toman (or 0.1
  /// when shown as rial, because the typed amounts are then in rial).
  double _toman(Rate? r) {
    if (r == null) return useRial.value ? 0.1 : 1.0;
    return r.price.toDouble();
  }

  String _name(Rate? r) => r == null ? moneyUnit : r.unit;

  String _format(double v) {
    if (v >= 1000) return formatPriceExact(v);
    var t = v.toStringAsFixed(v >= 1 ? 3 : 6);
    if (t.contains('.')) t = t.replaceFirst(RegExp(r'\.?0+$'), '');
    return faDigits(t).replaceAll('.', '٫');
  }

  /// Groups the digits of a number that may already be in rial.
  String formatPriceExact(double v) {
    final rounded = v.round();
    return faDigits(
      rounded.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => '٬',
      ),
    );
  }

  Future<void> _pick(bool isFrom) async {
    final pal = context.colors;
    final choice = await showModalBottomSheet<({Rate? rate})>(
      context: context,
      backgroundColor: pal.bg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: pal.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isFrom ? 'تبدیل از' : 'تبدیل به',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: pal.ink,
              ),
            ),
            const SizedBox(height: 10),
            _Option(
              leading: Icon(Icons.payments_rounded, color: pal.brand),
              title: moneyUnit,
              subtitle: useRial.value ? 'ریال ایران' : 'تومان ایران',
              onTap: () => Navigator.pop<({Rate? rate})>(ctx, (rate: null)),
            ),
            for (final r in all)
              _Option(
                leading: RateBadge(rate: r, size: 36),
                title: r.name,
                subtitle: '${r.code} • ${r.kind}',
                onTap: () => Navigator.pop<({Rate? rate})>(ctx, (rate: r)),
              ),
          ],
        ),
      ),
    );
    if (choice == null) return;
    setState(() => isFrom ? from = choice.rate : to = choice.rate);
  }

  void _swap() => setState(() {
    final t = from;
    from = to;
    to = t;
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final value = parseNumber(amount.text);
    final result = value == null
        ? null
        : value * _toman(from) / _toman(to);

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
                      'مبدل ارز',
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
              const SizedBox(height: 22),
              _Side(
                label: 'مقدار',
                rate: from,
                onPick: () => _pick(true),
                child: TextField(
                  controller: amount,
                  onChanged: (_) => setState(() {}),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: pal.ink,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: '۰',
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      haptic();
                      _swap();
                    },
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: pal.brand,
                        boxShadow: [
                          BoxShadow(
                            color: pal.brand.withValues(alpha: 0.35),
                            blurRadius: 14,
                            spreadRadius: -3,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(Icons.swap_vert_rounded, color: pal.onBrand),
                    ),
                  ),
                ),
              ),
              _Side(
                label: 'نتیجه',
                rate: to,
                onPick: () => _pick(false),
                highlight: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        result == null ? '—' : _format(result),
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: pal.brand,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (value != null && result != null && value != 0)
                Center(
                  child: Text(
                    '${_format(value)} ${_name(from)} = ${_format(result)} ${_name(to)}',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: pal.muted),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'نرخ‌ها همان نرخ‌های صفحهٔ ارز و طلا هستند. رمزارزها هنوز نمونه‌اند.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: pal.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Side extends StatelessWidget {
  final String label;
  final Rate? rate;
  final VoidCallback onPick;
  final Widget child;
  final bool highlight;

  const _Side({
    required this.label,
    required this.rate,
    required this.onPick,
    required this.child,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
      decoration: BoxDecoration(
        color: highlight ? pal.soft : pal.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: highlight ? null : pal.shadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11.5, color: pal.muted)),
                child,
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onPick,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: pal.bg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: pal.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (rate != null)
                    RateBadge(rate: rate!, size: 26)
                  else
                    Icon(Icons.payments_rounded, size: 22, color: pal.brand),
                  const SizedBox(width: 8),
                  Text(
                    rate == null ? moneyUnit : rate!.name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: pal.ink,
                    ),
                  ),
                  Icon(Icons.expand_more_rounded, size: 20, color: pal.muted),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _Option({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: SizedBox(width: 36, height: 36, child: Center(child: leading)),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: pal.ink,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: 11.5, color: pal.muted),
      ),
    );
  }
}
