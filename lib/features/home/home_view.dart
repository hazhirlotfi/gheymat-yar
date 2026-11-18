import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/product.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../account/profile.dart';
import '../categories/categories_page.dart';
import '../currency/currency_page.dart';
import '../currency/favorites.dart';
import '../currency/live_rates.dart';
import '../currency/rates.dart';
import '../cars/cars_page.dart';
import '../favorites/favorites_view.dart';
import '../laptop/laptop_page.dart';
import '../mobile/mobile_page.dart';
import '../search/search_page.dart';

Widget _pad(Widget child) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 24),
  child: child,
);

void _soon(BuildContext context) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    const SnackBar(content: Text('این بخش به‌زودی اضافه می‌شود')),
  );
}

class HomeView extends StatelessWidget {
  final VoidCallback onSeeAll;

  const HomeView({super.key, required this.onSeeAll});

  static final quick = <(IconData, String, WidgetBuilder)>[
    (Icons.star_rounded, 'علاقه‌مندی‌ها', (_) => const FavoritesPage()),
    (Icons.currency_exchange_rounded, 'ارز و طلا', (_) => const CurrencyPage()),
    (Icons.directions_car_filled_rounded, 'خودروها', (_) => const CarsPage()),
  ];

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;

    final picks = <(Product, String, WidgetBuilder)>[
      (phones[2], 'phones', (_) => const MobilePage()),
      (laptops[1], 'laptops', (_) => const LaptopPage()),
      (phones[5], 'phones', (_) => const MobilePage()),
      (laptops[5], 'laptops', (_) => const LaptopPage()),
      (phones[0], 'phones', (_) => const MobilePage()),
      (phones[9], 'phones', (_) => const MobilePage()),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(top: 16, bottom: 28),
        children: [
          _pad(const _Header()),
          const SizedBox(height: 24),
          _pad(
            Reveal(
              child: Text(
                'دنبال چی می‌گردی؟',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: pal.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          _pad(
            Text(
              'قیمت‌ها رو سریع پیدا کن و مقایسه کن',
              style: TextStyle(fontSize: 14, color: pal.muted),
            ),
          ),
          const SizedBox(height: 18),
          _pad(
            Reveal(
              delay: const Duration(milliseconds: 60),
              child: SearchPill(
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
            ),
          ),
          const SizedBox(height: 22),
          _pad(
            const Reveal(
              delay: Duration(milliseconds: 120),
              child: _MarketCard(),
            ),
          ),
          const SizedBox(height: 28),
          _pad(
            _SectionTitle(
              title: 'دسته‌بندی‌ها',
              action: 'مشاهده همه',
              onTap: onSeeAll,
            ),
          ),
          const SizedBox(height: 8),
          Reveal(
            delay: const Duration(milliseconds: 200),
            child: SizedBox(
              height: 128,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(24, 6, 24, 14),
                itemCount: allCategories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _MiniDeck(
                  category: allCategories[i],
                  colors: categoryDecks[i % categoryDecks.length],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _pad(const _SectionTitle(title: 'پرطرفدارها')),
          const SizedBox(height: 8),
          Reveal(
            delay: const Duration(milliseconds: 280),
            child: SizedBox(
              height: 220,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(24, 6, 24, 18),
                itemCount: picks.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _PickCard(
                  product: picks[i].$1,
                  imageDir: picks[i].$2,
                  page: picks[i].$3,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _pad(
            const _SectionTitle(title: 'دسترسی سریع'),
          ),
          const SizedBox(height: 12),
          _pad(
            Row(
              children: [
                for (var i = 0; i < quick.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    child: Reveal(
                      delay: Duration(milliseconds: 360 + i * 60),
                      child: _QuickTile(
                        icon: quick[i].$1,
                        label: quick[i].$2,
                        page: quick[i].$3,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onTap;

  const _SectionTitle({required this.title, this.action, this.onTap});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: pal.ink,
          ),
        ),
        const Spacer(),
        if (action != null)
          TextButton(
            onPressed: onTap,
            child: Text(
              '$action ‹',
              style: TextStyle(
                color: pal.brand,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        else
          const SizedBox(height: 40),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return ValueListenableBuilder<Profile>(
      valueListenable: profile,
      builder: (context, p, _) {
        final name = p.name.trim();
        final registered = p.isRegistered;
        return Row(
          children: [
            const LogoMark(),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'قیمت‌یار',
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: pal.primary,
                    ),
                  ),
                  Text(
                    registered
                        ? 'سلام، ${name.split(' ').first}'
                        : 'به قیمت‌یار خوش آمدی',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: pal.muted),
                  ),
                ],
              ),
            ),
            Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: pal.card,
                boxShadow: pal.shadow,
              ),
              child: const UserAvatar(size: 44),
            ),
          ],
        );
      },
    );
  }
}

/// Gradient "market today" card: USD, EUR and 18k gold at a glance.
/// Uses live prices when the rates server answers, sample prices otherwise.
class _MarketCard extends StatefulWidget {
  const _MarketCard();

  @override
  State<_MarketCard> createState() => _MarketCardState();
}

class _MarketCardState extends State<_MarketCard> {
  LiveSnapshot? live;

  @override
  void initState() {
    super.initState();
    loadCachedRates().then((saved) {
      if (mounted && live == null && saved != null) {
        setState(() => live = saved);
      }
    });
    _load();
  }

  Future<void> _load() async {
    try {
      final snapshot = await fetchRates();
      if (!mounted) return;
      setState(() => live = snapshot);
    } catch (_) {
      // keep showing the sample prices
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: favorites,
      builder: (context, _, _) => _content(context),
    );
  }

  Widget _content(BuildContext context) {
    final pal = context.colors;
    final isLive = live != null && !live!.stale && !live!.cached;
    final favs = [
      for (final id in favorites.value)
        if (rateById(id) case final r?) r,
    ];
    final items = favs.isEmpty
        ? <(String, Rate)>[
            ('دلار', fiatRates[0]),
            ('یورو', fiatRates[1]),
            ('طلا ۱۸', goldRates[0]),
          ]
        : [for (final r in favs.take(3)) (r.name, r)];
    final rows = [for (final (t, r) in items) (t, r.applyLive(live?.rates))];
    final end = Color.lerp(pal.brand, pal.accent, 0.4)!;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.push(
        context,
        softRoute((_) => const CurrencyPage()),
      ),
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
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [pal.brand, end],
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                start: -50,
                top: -90,
                child: Container(
                  width: 230,
                  height: 230,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.20),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                end: -16,
                bottom: -26,
                child: Icon(
                  Icons.show_chart_rounded,
                  size: 130,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          'بازار امروز',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: pal.onBrand,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isLive
                                      ? const Color(0xFF86EFAC)
                                      : const Color(0xFFFCD34D),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                isLive ? 'زنده' : (live?.cached == true ? 'ذخیره‌شده' : 'نمونه'),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: pal.onBrand,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.chevron_left_rounded,
                          color: pal.onBrand.withValues(alpha: 0.8),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        for (var i = 0; i < rows.length; i++) ...[
                          if (i > 0)
                            Container(
                              width: 1,
                              height: 54,
                              margin: const EdgeInsets.symmetric(horizontal: 10),
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                          Expanded(
                            child: _MarketCell(title: rows[i].$1, rate: rows[i].$2),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarketCell extends StatelessWidget {
  final String title;
  final Rate rate;

  const _MarketCell({required this.title, required this.rate});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final c = rate.change;
    final up = c != null && c > 0;
    final flat = c == null || c == 0;
    final tint = flat
        ? pal.onBrand.withValues(alpha: 0.7)
        : (up ? const Color(0xFF86EFAC) : const Color(0xFFFCA5A5));
    final pct = c == null
        ? '—'
        : '${faDigits(c.abs().toStringAsFixed(2)).replaceAll('.', '٫')}٪';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: pal.onBrand.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            formatPrice(rate.price),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: pal.onBrand,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!flat)
              Icon(
                up
                    ? Icons.arrow_drop_up_rounded
                    : Icons.arrow_drop_down_rounded,
                size: 20,
                color: tint,
              ),
            Text(
              pct,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: tint,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Compact gradient card for the horizontal category rail.
class _MiniDeck extends StatelessWidget {
  final Category category;
  final (Color, Color) colors;

  const _MiniDeck({required this.category, required this.colors});

  @override
  Widget build(BuildContext context) {
    final (from, to) = colors;
    final radius = BorderRadius.circular(24);

    return Container(
      width: 150,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 3,
            offset: const Offset(0, 1.5),
          ),
          BoxShadow(
            color: to.withValues(alpha: 0.35),
            blurRadius: 16,
            spreadRadius: -5,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [from, to],
            ),
          ),
          child: InkWell(
            onTap: () => category.page != null
                ? openCategory(context, category)
                : _soon(context),
            child: Stack(
              children: [
                if (category.photo != null)
                  Positioned.fill(child: CategoryPhoto(name: category.photo!)),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.30),
                          ),
                        ),
                        child: Icon(category.icon, size: 24, color: Colors.white),
                      ),
                      const Spacer(),
                      Text(
                        category.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Product card for the "popular" rail: photo on a soft tile, name, price.
class _PickCard extends StatelessWidget {
  final Product product;
  final String imageDir;
  final WidgetBuilder page;

  const _PickCard({
    required this.product,
    required this.imageDir,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      width: 152,
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: pal.shadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => Navigator.push(context, softRoute(page)),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 104,
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: pal.soft,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: ProductImage(
                    path: 'assets/images/$imageDir/${product.image}',
                    background: pal.soft,
                    cacheWidth: 300,
                    fallback: Icon(
                      Icons.image_rounded,
                      size: 40,
                      color: pal.border,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: pal.ink,
                  ),
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      formatShort(product.price),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: pal.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      moneyUnit,
                      style: TextStyle(fontSize: 10, color: pal.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;

  final WidgetBuilder page;

  const _QuickTile({
    required this.icon,
    required this.label,
    required this.page,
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
          onTap: () => Navigator.push(context, softRoute(page)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: pal.soft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 24, color: pal.brand),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: pal.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
