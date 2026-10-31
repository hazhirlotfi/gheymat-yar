import 'package:flutter/material.dart';

import '../../core/product.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'rates.dart';

class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key});

  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<CurrencyPage> {
  int tab = 0;
  bool searching = false;
  String query = '';

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    final rates = (tab == 0 ? fiatRates : cryptoRates)
        .where((r) => r.name.contains(q) || r.code.toLowerCase().contains(q))
        .toList();

    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            children: [
              Row(
                children: [
                  _CircleButton(
                    icon: searching ? Icons.close_rounded : Icons.search_rounded,
                    onTap: () => setState(() {
                      searching = !searching;
                      query = '';
                    }),
                  ),
                  const Expanded(
                    child: Text(
                      'ارز و ارز دیجیتال',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  _CircleButton(
                    icon: Icons.chevron_right_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (searching) ...[
                SearchPill(
                  hint: 'جستجوی ارز...',
                  onChanged: (v) => setState(() => query = v),
                ),
                const SizedBox(height: 20),
              ],
              const Text(
                'دنیای ارز، در یک نگاه',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: green,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'ارز دلخواهت را انتخاب کن و قیمت‌ها را مقایسه کن.',
                style: TextStyle(fontSize: 13, color: muted),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Text(
                    'ارزهای منتخب',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: paleGreen,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${faDigits('${featuredRates.length}')} ارز',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: green,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < featuredRates.length; i += 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _FeaturedCard(rate: featuredRates[i])),
                      const SizedBox(width: 12),
                      Expanded(
                        child: i + 1 < featuredRates.length
                            ? _FeaturedCard(rate: featuredRates[i + 1])
                            : const SizedBox(),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Text(
                    'همه نرخ‌ها',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'نرخ نمونه، ۸ آبان ۱۴۰۵',
                    style: TextStyle(fontSize: 11, color: muted),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Tabs(index: tab, onChanged: (i) => setState(() => tab = i)),
              const SizedBox(height: 14),
              if (rates.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      'موردی پیدا نشد',
                      style: TextStyle(fontSize: 14, color: muted),
                    ),
                  ),
                )
              else
                for (final r in rates)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _RateRow(rate: r),
                  ),
              const SizedBox(height: 12),
              const _InfoCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: card,
          boxShadow: softShadow,
        ),
        child: Icon(icon, color: ink, size: 24),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final Rate rate;
  final double size;

  const _Badge({required this.rate, required this.size});

  @override
  Widget build(BuildContext context) {
    final icon = rate.icon;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: rate.bg,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      alignment: Alignment.center,
      child: icon != null
          ? Icon(icon, size: size * 0.52, color: rate.fg)
          : Text(
              rate.label,
              style: TextStyle(
                fontSize: rate.label.length > 2 ? size * 0.26 : size * 0.45,
                fontWeight: FontWeight.w700,
                color: rate.fg,
              ),
            ),
    );
  }
}

class _Change extends StatelessWidget {
  final double? change;

  const _Change(this.change);

  @override
  Widget build(BuildContext context) {
    final c = change;
    final color = c == null || c == 0 ? muted : (c > 0 ? profit : loss);
    final icon = c == null || c == 0
        ? null
        : (c > 0 ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded);
    final text = c == null
        ? '—'
        : '${faDigits(c.abs().toStringAsFixed(2)).replaceAll('.', '٫')}٪';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Icon(icon, size: 18, color: color),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final Rate rate;

  const _FeaturedCard({required this.rate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: softShadow,
      ),
      child: Column(
        children: [
          _Badge(rate: rate, size: 60),
          const SizedBox(height: 10),
          Text(
            rate.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${rate.code} • ${rate.kind}',
            style: const TextStyle(fontSize: 11, color: muted),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: paleGreen.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'تومان',
                        style: TextStyle(fontSize: 10, color: muted),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        formatPrice(rate.price),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: green,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                _Change(rate.change),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const _Tabs({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const labels = ['ارز', 'ارز دیجیتال'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: softShadow,
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Material(
                color: i == index ? paleGreen : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onChanged(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                        color: i == index ? green : muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RateRow extends StatelessWidget {
  final Rate rate;

  const _RateRow({required this.rate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: softShadow,
      ),
      child: Row(
        children: [
          _Badge(rate: rate, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rate.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${rate.code} • ${rate.kind}',
                  style: const TextStyle(fontSize: 11, color: muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${formatPrice(rate.price)} تومان',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                _Change(rate.change),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: paleGreen.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: paleGreen),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_rounded, color: profit, size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'برای دیدن جزئیات، وارد صفحه هر ارز شو.',
              style: TextStyle(fontSize: 12, color: ink),
            ),
          ),
        ],
      ),
    );
  }
}
