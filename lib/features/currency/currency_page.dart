import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/product.dart';
import '../../core/search_text.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'live_rates.dart';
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
  LiveSnapshot? live;
  bool failed = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    load();
    timer = Timer.periodic(const Duration(seconds: 60), (_) => load());
  }

  @override
  void dispose() {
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

  bool get fresh => live != null && !live!.stale && !failed;

  String get status {
    final s = live;
    if (s == null) return 'نرخ نمونه، ۸ آبان ۱۴۰۵';
    String two(int n) => faDigits(n.toString().padLeft(2, '0'));
    final time = '${two(s.updatedAt.hour)}:${two(s.updatedAt.minute)}';
    return fresh
        ? 'زنده · آخرین به‌روزرسانی $time'
        : 'قدیمی · آخرین به‌روزرسانی $time';
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final rates = [fiatRates, cryptoRates, goldRates][tab]
        .map((r) => r.applyLive(live?.rates))
        .where((r) => matchesQuery('${r.name} ${r.code}', query))
        .toList();

    return Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.fromLTRB(24, 12, 24, 24),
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
                  _CircleButton(
                    icon: Icons.chevron_right_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
              SizedBox(height: 20),
              if (searching) ...[
                SearchPill(
                  hint: 'جستجوی ارز...',
                  onChanged: (v) => setState(() => query = v),
                ),
                SizedBox(height: 20),
              ],
              Text(
                'دنیای ارز و طلا، در یک نگاه',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: pal.primary,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'ارز دلخواهت را انتخاب کن و قیمت‌ها را مقایسه کن.',
                style: TextStyle(fontSize: 13, color: pal.muted),
              ),
              SizedBox(height: 22),
              Row(
                children: [
                  Text(
                    'ارزهای منتخب',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: pal.ink,
                    ),
                  ),
                  Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: pal.soft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${faDigits('${featuredRates.length}')} مورد',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: pal.brand,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 14),
              for (var i = 0; i < featuredRates.length; i += 2)
                Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _FeaturedCard(
                          rate: featuredRates[i].applyLive(live?.rates),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: i + 1 < featuredRates.length
                            ? _FeaturedCard(
                                rate: featuredRates[i + 1].applyLive(live?.rates),
                              )
                            : SizedBox(),
                      ),
                    ],
                  ),
                ),
              SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    'همه نرخ‌ها',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: pal.ink,
                    ),
                  ),
                  Spacer(),
                  if (fresh) Icon(Icons.circle, size: 8, color: pal.profit),
                  if (fresh) SizedBox(width: 4),
                  Text(
                    status,
                    style: TextStyle(fontSize: 11, color: pal.muted),
                  ),
                ],
              ),
              SizedBox(height: 12),
              SegmentedTabs(
                labels: ['ارز', 'ارز دیجیتال', 'طلا و سکه'],
                index: tab,
                onChanged: (i) => setState(() => tab = i),
              ),
              if (tab == 1)
                Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    'نرخ ارز دیجیتال هنوز نمونه است و زنده نیست.',
                    style: TextStyle(fontSize: 11, color: pal.muted),
                  ),
                ),
              SizedBox(height: 14),
              if (rates.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      'موردی پیدا نشد',
                      style: TextStyle(fontSize: 14, color: pal.muted),
                    ),
                  ),
                )
              else
                for (final r in rates)
                  Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: _RateRow(rate: r),
                  ),
              SizedBox(height: 12),
              _InfoCard(),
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
    final pal = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pal.card,
          boxShadow: pal.shadow,
        ),
        child: Icon(icon, color: pal.ink, size: 24),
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
    final pal = context.colors;
    final icon = rate.icon;
    var fg = rate.fg ?? pal.brand;
    if (pal.brightness == Brightness.dark && fg.computeLuminance() < 0.1) {
      fg = pal.ink;
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: rate.fg == null ? pal.soft : fg.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      alignment: Alignment.center,
      child: icon != null
          ? Icon(icon, size: size * 0.52, color: fg)
          : Text(
              rate.label,
              style: TextStyle(
                fontSize: rate.label.length > 2 ? size * 0.26 : size * 0.45,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final Rate rate;

  const _FeaturedCard({required this.rate});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: pal.shadow,
      ),
      child: Column(
        children: [
          _Badge(rate: rate, size: 60),
          SizedBox(height: 10),
          Text(
            rate.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: pal.ink,
            ),
          ),
          SizedBox(height: 2),
          Text(
            '${rate.code} • ${rate.kind}',
            style: TextStyle(fontSize: 11, color: pal.muted),
          ),
          SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: pal.soft.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'تومان',
                        style: TextStyle(fontSize: 10, color: pal.muted),
                      ),
                      SizedBox(width: 6),
                      Text(
                        formatPrice(rate.price),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: pal.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 6),
                ChangeChip(rate.change),
              ],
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
    final pal = context.colors;
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: pal.shadow,
      ),
      child: Row(
        children: [
          _Badge(rate: rate, size: 46),
          SizedBox(width: 12),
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
                SizedBox(height: 2),
                Text(
                  '${rate.code} • ${rate.kind}',
                  style: TextStyle(fontSize: 11, color: pal.muted),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${formatPrice(rate.price)} تومان',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: pal.ink,
                    ),
                  ),
                ),
                SizedBox(height: 6),
                ChangeChip(rate.change),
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
    final pal = context.colors;
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: pal.soft.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: pal.soft),
      ),
      child: Row(
        children: [
          Icon(Icons.info_rounded, color: pal.profit, size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'برای دیدن جزئیات، وارد صفحه هر ارز شو.',
              style: TextStyle(fontSize: 12, color: pal.ink),
            ),
          ),
        ],
      ),
    );
  }
}
