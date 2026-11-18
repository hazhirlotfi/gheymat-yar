import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/product.dart';
import '../../core/search_text.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'car_details_page.dart';
import 'car_photo.dart';
import 'cars.dart';

class CarsPage extends StatefulWidget {
  const CarsPage({super.key});

  @override
  State<CarsPage> createState() => _CarsPageState();
}

class _CarsPageState extends State<CarsPage> {
  static const brands = [
    ('همه', Icons.apps_rounded, ''),
    (ikco, Icons.directions_car_filled_rounded, ikco),
    (saipa, Icons.drive_eta_rounded, saipa),
  ];

  int brand = 0;
  String query = '';
  int sort = 0; // 0 default, 1 cheapest, 2 most expensive, 3 biggest bubble

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final selected = brands[brand].$3;
    final items = cars
        .where(
          (c) =>
              (selected.isEmpty || c.brand == selected) &&
              matchesQuery('${c.name} ${c.brand}', query),
        )
        .toList();
    switch (sort) {
      case 1:
        items.sort((a, b) => a.market.compareTo(b.market));
      case 2:
        items.sort((a, b) => b.market.compareTo(a.market));
      case 3:
        items.sort(
          (a, b) => (b.market - b.factory).compareTo(a.market - a.factory),
        );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'خودروها',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: pal.primary,
          ),
        ),
        backgroundColor: pal.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            'خودروهای ایرانی',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: pal.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'قیمت بازار و کارخانه، نرخ نمونه ۸ آبان ۱۴۰۵',
            style: TextStyle(fontSize: 12, color: pal.muted),
          ),
          const SizedBox(height: 18),
          SearchPill(
            hint: 'جستجوی خودرو (برند، مدل)...',
            onChanged: (v) => setState(() => query = v),
          ),
          const SizedBox(height: 12),
          SortPills(
            labels: const [
              'پیش‌فرض',
              'ارزان‌ترین',
              'گران‌ترین',
              'بیشترین حباب',
            ],
            index: sort,
            onChanged: (i) => setState(() => sort = i),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var i = 0; i < brands.length; i++)
                _BrandBubble(
                  label: brands[i].$1,
                  icon: brands[i].$2,
                  selected: brand == i,
                  onTap: () => setState(() => brand = i),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Text(
                'همه خودروها',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: pal.ink,
                ),
              ),
              const Spacer(),
              Text(
                '${faDigits('${items.length}')} خودرو',
                style: TextStyle(fontSize: 12, color: pal.muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'موردی پیدا نشد',
                  style: TextStyle(fontSize: 14, color: pal.muted),
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 258,
              ),
              itemCount: items.length,
              itemBuilder: (context, i) => Reveal(
                key: ValueKey(items[i].name),
                delay: Duration(milliseconds: 40 * (i < 6 ? i : 6)),
                child: _CarCard(car: items[i]),
              ),
            ),
        ],
      ),
    );
  }
}

/// Round brand filter, in the style of a story bubble.
class _BrandBubble extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _BrandBubble({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: kFast,
            curve: Curves.easeOut,
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? pal.brand : pal.card,
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: pal.brand.withValues(alpha: 0.35),
                        blurRadius: 14,
                        spreadRadius: -3,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : pal.shadow,
            ),
            child: Icon(
              icon,
              size: 28,
              color: selected ? pal.onBrand : pal.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? pal.ink : pal.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _CarCard extends StatelessWidget {
  final Car car;

  const _CarCard({required this.car});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: pal.shadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => Navigator.push(
            context,
            softRoute((_) => CarDetailsPage(car: car)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 116,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'car-${car.name}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: CarPhoto(car: car),
                        ),
                      ),
                      PositionedDirectional(
                        start: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            car.brand,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  car.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: pal.ink,
                  ),
                ),
                const Spacer(),
                Text(
                  'قیمت بازار',
                  style: TextStyle(fontSize: 10.5, color: pal.muted),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    children: [
                      Text(
                        formatShort(car.market),
                        style: TextStyle(
                          fontSize: 14.5,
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
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 22,
                  child: Row(
                    children: [
                      if (car.change != null) ChangeChip(car.change),
                      const Spacer(),
                      Icon(
                        Icons.chevron_left_rounded,
                        size: 20,
                        color: pal.muted,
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
