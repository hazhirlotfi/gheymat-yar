import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../categories/categories_page.dart';
import '../search/search_page.dart';

class HomeView extends StatelessWidget {
  final VoidCallback onSeeAll;

  const HomeView({super.key, required this.onSeeAll});

  static const quick = [
    (Icons.compare_arrows_rounded, 'مقایسه محصولات'),
    (Icons.favorite_rounded, 'علاقه‌مندی‌ها'),
    (Icons.history_rounded, 'آخرین جستجوها'),
  ];

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          const _Header(),
          const SizedBox(height: 28),
          Text(
            'دنبال چی می‌گردی؟',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: pal.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'قیمت‌ها رو سریع پیدا کن و مقایسه کن',
            style: TextStyle(fontSize: 15, color: pal.muted),
          ),
          const SizedBox(height: 22),
          SearchPill(
            hint: 'نام محصول را جستجو کن...',
            filter: true,
            onTap: () => Navigator.push(
              context,
              softRoute((_) => const SearchPage()),
            ),
            onFilterTap: () => Navigator.push(
              context,
              softRoute((_) => const SearchPage(openFilters: true)),
            ),
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'دسته‌بندی‌ها',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: pal.ink,
                ),
              ),
              TextButton(
                onPressed: onSeeAll,
                child: Text(
                  'مشاهده همه ‹',
                  style: TextStyle(
                    color: pal.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.0,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            children: [
              for (final (i, c) in allCategories.take(6).indexed)
                Reveal(
                  delay: Duration(milliseconds: 60 + i * 45),
                  child: _CategoryTile(
                    icon: c.icon,
                    label: c.name,
                    onTap: () => openCategory(context, c),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Icon(Icons.bolt_rounded, color: pal.primary, size: 24),
              const SizedBox(width: 4),
              Text(
                'دسترسی سریع',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: pal.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < quick.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: Reveal(
                    delay: Duration(milliseconds: 360 + i * 60),
                    child: _QuickTile(icon: quick[i].$1, label: quick[i].$2),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          const Reveal(
            delay: Duration(milliseconds: 520),
            child: _PromoBanner(),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Row(
      children: [
        LogoMark(),
        const SizedBox(width: 8),
        Text(
          'قیمت‌یار',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: pal.primary,
          ),
        ),
        Spacer(),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: pal.card,
            boxShadow: pal.shadow,
          ),
          child: Icon(Icons.person_rounded, color: pal.primary, size: 26),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.icon,
    required this.label,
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: pal.soft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 30, color: pal.primary),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: pal.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;

  const _QuickTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Material(
      color: pal.soft,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {},
        child: SizedBox(
          height: 84,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 28, color: pal.primary),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: pal.ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: pal.brand,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: pal.brand.withValues(alpha: 0.35),
            blurRadius: 18,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
          ...pal.shadow.take(2),
        ],
      ),
      child: Row(
        children: [
          _ChartArt(),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'هوشمندتر خرید کن!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: pal.onBrand,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'با قیمت‌یار، همیشه بهترین قیمت رو پیدا کن.',
                  style: TextStyle(
                    fontSize: 12,
                    color: pal.onBrand.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: pal.onBrand,
            ),
            child: Icon(Icons.chevron_left_rounded, color: pal.brand),
          ),
        ],
      ),
    );
  }
}

class _ChartArt extends StatelessWidget {
  const _ChartArt();

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    Widget bar(double h, double a) => Container(
      width: 16,
      height: h,
      decoration: BoxDecoration(
        color: pal.onBrand.withValues(alpha: a),
        borderRadius: BorderRadius.circular(5),
      ),
    );

    return SizedBox(
      width: 78,
      height: 72,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                bar(52, 0.6),
                const SizedBox(width: 6),
                bar(38, 0.4),
                const SizedBox(width: 6),
                bar(24, 0.25),
              ],
            ),
          ),
          Align(
            alignment: Alignment.topLeft,
            child: Icon(Icons.trending_up_rounded, color: pal.onBrand, size: 36),
          ),
        ],
      ),
    );
  }
}
