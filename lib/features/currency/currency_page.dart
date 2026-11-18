import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/jalali.dart';
import '../../core/motion.dart';
import '../../core/product.dart';
import '../../core/search_text.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'converter_page.dart';
import 'favorites.dart';
import 'coin_badge.dart';
import 'gold_bubble.dart';
import 'gold_calculator_page.dart';
import 'live_rates.dart';
import 'rate_chart.dart';
import 'rate_details_page.dart';
import 'rate_widgets.dart';
import 'rates.dart';

enum _Sort { normal, gainers, losers }

class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key});

  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<CurrencyPage> {
  int tab = 0;
  bool searching = false;
  String query = '';
  _Sort sort = _Sort.normal;
  LiveSnapshot? live;
  bool failed = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    loadCachedRates().then((saved) {
      if (mounted && live == null && saved != null) {
        setState(() => live = saved);
      }
    });
    load();
    _applyInterval();
    refreshSeconds.addListener(_applyInterval);
  }

  /// Follows the auto refresh choice in the settings (0 = off).
  void _applyInterval() {
    timer?.cancel();
    timer = null;
    final s = refreshSeconds.value;
    if (s > 0) timer = Timer.periodic(Duration(seconds: s), (_) => load());
  }

  @override
  void dispose() {
    refreshSeconds.removeListener(_applyInterval);
    timer?.cancel();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final snapshot = await fetchRates();
      if (!mounted) return;
      setState(() {
        live = snapshot;
        failed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => failed = true);
    }
  }

  bool get fresh => live != null && !live!.stale && !live!.cached && !failed;

  String get status {
    final s = live;
    if (s == null) return 'نرخ نمونه، ۸ آبان ۱۴۰۵';
    String two(int n) => faDigits(n.toString().padLeft(2, '0'));
    final at = s.updatedAt;
    final now = DateTime.now();
    final today = at.year == now.year && at.month == now.month && at.day == now.day;
    final time = '${two(at.hour)}:${two(at.minute)}';
    final stamp = today ? time : '${jalaliShort(at)} $time';
    if (s.cached) return 'ذخیره‌شده · $stamp';
    return fresh ? 'زنده · $stamp' : 'قدیمی · $stamp';
  }

  void open(Rate r) => Navigator.push(
    context,
    softRoute((_) => RateDetailsPage(rate: r, live: live)),
  );

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final usd = fiatRates.first.applyLive(live?.rates);
    final gold18 = goldRates.first.applyLive(live?.rates);
    final usdPrice = usd.price.toDouble();

    var rates = [fiatRates, cryptoRates, goldRates][tab]
        .map((r) => r.applyLive(live?.rates))
        .where((r) => matchesQuery('${r.name} ${r.code}', query))
        .toList();
    if (sort != _Sort.normal) {
      rates.sort(
        (a, b) => sort == _Sort.gainers
            ? (b.change ?? 0).compareTo(a.change ?? 0)
            : (a.change ?? 0).compareTo(b.change ?? 0),
      );
    }
    final emami = goldRates
        .firstWhere((r) => r.liveKey == 'EMAMI')
        .applyLive(live?.rates);

    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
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
                        'ارز، طلا و رمزارز',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: pal.ink,
                        ),
                      ),
                    ),
                    CircleIconButton(
                      icon: Icons.currency_exchange_rounded,
                      onTap: () => Navigator.push(
                        context,
                        softRoute((_) => ConverterPage(live: live)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleIconButton(
                      icon: searching
                          ? Icons.close_rounded
                          : Icons.search_rounded,
                      onTap: () => setState(() {
                        searching = !searching;
                        query = '';
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    jalaliDateWithWeekday(DateTime.now()),
                    style: TextStyle(fontSize: 12, color: pal.muted),
                  ),
                ),
                const SizedBox(height: 14),
                if (searching) ...[
                  SearchPill(
                    hint: 'جستجوی ارز، طلا، سکه...',
                    autofocus: true,
                    onChanged: (v) => setState(() => query = v),
                  ),
                  const SizedBox(height: 18),
                ],
                Reveal(child: _HeroCard(rate: usd, status: status, fresh: fresh, onTap: () => open(usd))),
                ValueListenableBuilder<Set<String>>(
                  valueListenable: favorites,
                  builder: (context, set, _) {
                    final favs = [
                      for (final id in set)
                        if (rateById(id) case final r?) r.applyLive(live?.rates),
                    ];
                    if (favs.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionTitle('علاقه‌مندی‌ها', icon: Icons.star_rounded),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 96,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              clipBehavior: Clip.none,
                              itemCount: favs.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (_, i) => _FavCard(
                                rate: favs[i],
                                onTap: () => open(favs[i]),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 22),
                SegmentedTabs(
                  labels: const ['ارز', 'ارز دیجیتال', 'طلا و سکه'],
                  index: tab,
                  onChanged: (i) => setState(() => tab = i),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final (s, label) in const [
                        (_Sort.normal, 'پیش‌فرض'),
                        (_Sort.gainers, 'بیشترین رشد'),
                        (_Sort.losers, 'بیشترین افت'),
                      ])
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: _Pill(
                            label: label,
                            selected: sort == s,
                            onTap: () => setState(() => sort = s),
                          ),
                        ),
                    ],
                  ),
                ),
                if (tab == 1)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      'نرخ ارز دیجیتال هنوز نمونه است و زنده نیست.',
                      style: TextStyle(fontSize: 11, color: pal.muted),
                    ),
                  ),
                if (tab == 2 && query.isEmpty) ...[
                  const SizedBox(height: 14),
                  GoldBubbleCard(coin: emami, gold18: gold18),
                  const SizedBox(height: 12),
                  _ToolCard(
                    title: 'ماشین‌حساب طلا',
                    subtitle: 'وزن، عیار، اجرت و مالیات را بزن و مبلغ را ببین',
                    leading: const GoldBarBadge(size: 40),
                    onTap: () => Navigator.push(
                      context,
                      softRoute((_) => GoldCalculatorPage(live: live)),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (rates.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'موردی پیدا نشد',
                        style: TextStyle(fontSize: 14, color: pal.muted),
                      ),
                    ),
                  )
                else
                  for (final (i, r) in rates.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Reveal(
                        key: ValueKey('$tab-${r.id}'),
                        delay: Duration(milliseconds: 35 * (i < 6 ? i : 6)),
                        child: RateRow(
                          rate: r,
                          usdPrice: r.isCrypto ? usdPrice : null,
                          onTap: () => open(r),
                        ),
                      ),
                    ),
                const SizedBox(height: 8),
                Text(
                  'قیمت‌ها فقط برای اطلاع‌رسانی است و خرید و فروش انجام نمی‌شود.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: pal.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final IconData? icon;

  const _SectionTitle(this.text, {this.icon});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: const Color(0xFFE0B13A)),
          const SizedBox(width: 6),
        ],
        Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: pal.ink,
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: kFast,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? pal.brand : pal.card,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? pal.onBrand : pal.muted,
          ),
        ),
      ),
    );
  }
}

/// Big dollar card at the top: price, day change and a sample sparkline.
class _HeroCard extends StatelessWidget {
  final Rate rate;
  final String status;
  final bool fresh;
  final VoidCallback onTap;

  const _HeroCard({
    required this.rate,
    required this.status,
    required this.fresh,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final end = Color.lerp(pal.brand, pal.accent, 0.4)!;
    final series = sampleSeries(rate, ChartRange.day);
    final c = rate.change ?? 0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: pal.brand.withValues(alpha: 0.35),
              blurRadius: 22,
              spreadRadius: -6,
              offset: const Offset(0, 12),
            ),
            ...pal.shadow.take(2),
          ],
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [pal.brand, end],
          ),
        ),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'دلار آمریکا',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: pal.onBrand.withValues(alpha: 0.9),
                  ),
                ),
                const Spacer(),
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: fresh
                        ? const Color(0xFF86EFAC)
                        : const Color(0xFFFCD34D),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    color: pal.onBrand.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              formatPrice(rate.price),
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: pal.onBrand,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              moneyUnit,
                              style: TextStyle(
                                fontSize: 12,
                                color: pal.onBrand.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          c == 0
                              ? 'بدون تغییر'
                              : '${c > 0 ? '+' : '−'}${faDigits(c.abs().toStringAsFixed(2)).replaceAll('.', '٫')}٪',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: pal.onBrand,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 110,
                  height: 48,
                  child: Sparkline(values: series, color: pal.onBrand),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FavCard extends StatelessWidget {
  final Rate rate;
  final VoidCallback onTap;

  const _FavCard({required this.rate, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: pal.card,
          borderRadius: BorderRadius.circular(20),
          boxShadow: pal.shadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                RateBadge(rate: rate, size: 28),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    rate.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: pal.ink,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                formatShortPrice(rate.price),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: pal.primary,
                ),
              ),
            ),
            const SizedBox(height: 4),
            ChangeChip(rate.change),
          ],
        ),
      ),
    );
  }
}

/// Full number for small prices, short form for the huge crypto ones.
String formatShortPrice(int price) =>
    price >= 1000000000 ? formatShort(price) : formatPrice(price);

class _ToolCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget leading;
  final VoidCallback onTap;

  const _ToolCard({
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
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
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                leading,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: pal.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 11.5, color: pal.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_left_rounded, color: pal.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
