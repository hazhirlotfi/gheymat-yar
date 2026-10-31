import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../categories/categories_page.dart';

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
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          const _Header(),
          const SizedBox(height: 28),
          const Text(
            'دنبال چی می‌گردی؟',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: green,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'قیمت‌ها رو سریع پیدا کن و مقایسه کن',
            style: TextStyle(fontSize: 15, color: muted),
          ),
          const SizedBox(height: 22),
          const SearchPill(hint: 'نام محصول را جستجو کن...', filter: true),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'دسته‌بندی‌ها',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              TextButton(
                onPressed: onSeeAll,
                child: const Text(
                  'مشاهده همه ‹',
                  style: TextStyle(
                    color: green,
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
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final c in allCategories.take(6))
                _CategoryTile(
                  icon: c.icon,
                  label: c.name,
                  onTap: () => openCategory(context, c),
                ),
            ],
          ),
          const SizedBox(height: 28),
          const Row(
            children: [
              Icon(Icons.bolt_rounded, color: green, size: 24),
              SizedBox(width: 4),
              Text(
                'دسترسی سریع',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < quick.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: _QuickTile(icon: quick[i].$1, label: quick[i].$2)),
              ],
            ],
          ),
          const SizedBox(height: 24),
          const _PromoBanner(),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const LogoMark(),
        const SizedBox(width: 8),
        const Text(
          'قیمت‌یار',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: green,
          ),
        ),
        const Spacer(),
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: card,
            boxShadow: softShadow,
          ),
          child: const Icon(Icons.person_rounded, color: green, size: 26),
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
    return Container(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: softShadow,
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
                  color: paleGreen,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, size: 30, color: green),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: ink,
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
    return Material(
      color: paleGreen,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {},
        child: SizedBox(
          height: 84,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 28, color: green),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: ink),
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
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: green,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          const _ChartArt(),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'هوشمندتر خرید کن!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'با قیمت‌یار، همیشه بهترین قیمت رو پیدا کن.',
                  style: TextStyle(fontSize: 12, color: Color(0xFFD5E6DB)),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: const Icon(Icons.chevron_left_rounded, color: green),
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
    Widget bar(double h, double a) => Container(
      width: 16,
      height: h,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: a),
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
          const Align(
            alignment: Alignment.topLeft,
            child: Icon(Icons.trending_up_rounded, color: Colors.white, size: 36),
          ),
        ],
      ),
    );
  }
}
