import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/product.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../cars/car_details_page.dart';
import '../cars/car_photo.dart';
import '../cars/cars.dart';
import '../currency/currency_page.dart';
import '../currency/favorites.dart';
import '../currency/live_rates.dart';
import '../currency/rate_details_page.dart';
import '../currency/rate_widgets.dart';
import '../currency/rates.dart';
import '../laptop/laptop_page.dart';
import '../mobile/mobile_page.dart';

({String dir, Product product})? _productById(String id) {
  if (!id.startsWith('p:')) return null;
  for (final (dir, list) in [('phones', phones), ('laptops', laptops)]) {
    for (final p in list) {
      if (productId(dir, p) == id) return (dir: dir, product: p);
    }
  }
  return null;
}

/// Opens the watchlist as its own page (used from the home screen).
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Backdrop(
        child: SafeArea(child: FavoritesView(onBack: () => Navigator.pop(context))),
      ),
    );
  }
}

/// The علاقه‌مندی‌ها tab: everything the user starred, in one place.
class FavoritesView extends StatefulWidget {
  final VoidCallback? onBack;

  const FavoritesView({super.key, this.onBack});

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView> {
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
    final pal = context.colors;

    return ValueListenableBuilder<Set<String>>(
      valueListenable: favorites,
      builder: (context, set, _) {
        final rates = [
          for (final id in set)
            if (rateById(id) case final r?) r.applyLive(live?.rates),
        ];
        final saved = [
          for (final id in set)
            if (carById(id) case final c?) c,
        ];
        final products = [
          for (final id in set)
            if (_productById(id) case final p?) p,
        ];
        final usd = fiatRates.first.applyLive(live?.rates).price.toDouble();
        final empty = rates.isEmpty && saved.isEmpty && products.isEmpty;
        final total = rates.length + saved.length + products.length;

        return RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Row(
                children: [
                  if (widget.onBack != null) ...[
                    CircleIconButton(
                      icon: Icons.chevron_right_rounded,
                      onTap: widget.onBack!,
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'علاقه‌مندی‌ها',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: pal.primary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          empty
                              ? 'آنچه ستاره‌دار کنی اینجا جمع می‌شود.'
                              : '${faDigits('$total')} مورد زیر نظر توست',
                          style: TextStyle(fontSize: 12, color: pal.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (empty)
                const Reveal(child: _EmptyState())
              else ...[
                if (rates.isNotEmpty) ...[
                  _Title('ارز، طلا و رمزارز', icon: Icons.currency_exchange_rounded),
                  const SizedBox(height: 10),
                  for (final (i, r) in rates.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Reveal(
                        key: ValueKey('fav-${r.id}'),
                        delay: Duration(milliseconds: 35 * (i < 6 ? i : 6)),
                        child: RateRow(
                          rate: r,
                          usdPrice: r.isCrypto ? usd : null,
                          onTap: () => Navigator.push(
                            context,
                            softRoute((_) => RateDetailsPage(rate: r, live: live)),
                          ),
                        ),
                      ),
                    ),
                ],
                if (saved.isNotEmpty) ...[
                  SizedBox(height: rates.isEmpty ? 0 : 12),
                  _Title('خودروها', icon: Icons.directions_car_filled_rounded),
                  const SizedBox(height: 10),
                  for (final (i, c) in saved.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Reveal(
                        key: ValueKey('fav-${c.id}'),
                        delay: Duration(milliseconds: 35 * (i < 6 ? i : 6)),
                        child: _CarTile(car: c),
                      ),
                    ),
                ],
                if (products.isNotEmpty) ...[
                  SizedBox(height: rates.isEmpty && saved.isEmpty ? 0 : 12),
                  _Title('موبایل و لپ‌تاپ', icon: Icons.devices_rounded),
                  const SizedBox(height: 10),
                  for (final (i, p) in products.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Reveal(
                        key: ValueKey('fav-${productId(p.dir, p.product)}'),
                        delay: Duration(milliseconds: 35 * (i < 6 ? i : 6)),
                        child: _ProductTile(dir: p.dir, product: p.product),
                      ),
                    ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Title extends StatelessWidget {
  final String text;
  final IconData icon;

  const _Title(this.text, {required this.icon});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Row(
      children: [
        Icon(icon, size: 18, color: pal.brand),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: pal.ink,
          ),
        ),
      ],
    );
  }
}

class _CarTile extends StatelessWidget {
  final Car car;

  const _CarTile({required this.car});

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
          onTap: () => Navigator.push(
            context,
            softRoute((_) => CarDetailsPage(car: car)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
            child: Row(
              children: [
                SizedBox(
                  width: 78,
                  height: 58,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: CarPhoto(car: car, cacheWidth: 240),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        car.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: pal.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${car.brand} • ${formatShort(car.market)} $moneyUnit',
                        style: TextStyle(fontSize: 11.5, color: pal.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => toggleFavorite(car.id),
                  icon: const Icon(
                    Icons.star_rounded,
                    size: 22,
                    color: Color(0xFFE0B13A),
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

class _ProductTile extends StatelessWidget {
  final String dir;
  final Product product;

  const _ProductTile({required this.dir, required this.product});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final id = productId(dir, product);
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
          onTap: () => Navigator.push(
            context,
            softRoute(
              (_) => dir == 'phones' ? const MobilePage() : const LaptopPage(),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: ProductImage(
                    path: 'assets/images/$dir/${product.image}',
                    background: pal.card,
                    cacheWidth: 168,
                    fallback: Icon(
                      Icons.image_rounded,
                      size: 32,
                      color: pal.border,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: pal.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${product.variant} • ${formatShort(product.price)} $moneyUnit',
                        style: TextStyle(fontSize: 11.5, color: pal.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => toggleFavorite(id),
                  icon: const Icon(
                    Icons.star_rounded,
                    size: 22,
                    color: Color(0xFFE0B13A),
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

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(28),
        boxShadow: pal.shadow,
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(color: pal.soft, shape: BoxShape.circle),
            child: Icon(Icons.star_rounded, size: 38, color: pal.brand),
          ),
          const SizedBox(height: 18),
          Text(
            'هنوز چیزی ستاره‌دار نکرده‌ای',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: pal.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'روی ستارهٔ هر ارز، سکه، خودرو، موبایل یا لپ‌تاپ بزن تا قیمتش همین‌جا و روی صفحهٔ اصلی در دسترس باشد.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, height: 1.8, color: pal.muted),
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: pal.brand,
              foregroundColor: pal.onBrand,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () => Navigator.push(
              context,
              softRoute((_) => const CurrencyPage()),
            ),
            child: const Text('رفتن به ارز و طلا'),
          ),
        ],
      ),
    );
  }
}
