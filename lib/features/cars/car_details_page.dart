import 'package:flutter/material.dart';

import '../../core/product.dart';
import '../../core/theme.dart';
import '../currency/favorites.dart';
import 'car_photo.dart';
import 'car_specs.dart';
import 'cars.dart';

/// Full-screen details for one car: photo, short description, key features,
/// spec list and a price panel. Information only, nothing to buy.
class CarDetailsPage extends StatefulWidget {
  final Car car;

  const CarDetailsPage({super.key, required this.car});

  @override
  State<CarDetailsPage> createState() => _CarDetailsPageState();
}

class _CarDetailsPageState extends State<CarDetailsPage> {
  static const heroHeight = 300.0;
  static const overlap = 34.0;

  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final car = widget.car;
    final spec = specFor(car);
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final gap = car.market - car.factory;
    final percent = (gap / car.factory * 100).round();

    return Scaffold(
      backgroundColor: pal.bg,
      body: Stack(
        children: [
          // photo stays put while the sheet scrolls over it
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: heroHeight + 40,
            child: Hero(
              tag: 'car-${car.name}',
              child: CarPhoto(car: car, cacheWidth: 1080),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: heroHeight,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.55),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.30),
                  ],
                  stops: const [0, 0.5, 1],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(top: heroHeight - overlap),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: size.height - (heroHeight - overlap),
                ),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(22, 24, 22, pad.bottom + 28),
                  decoration: BoxDecoration(
                    color: pal.card,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(34),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 24,
                        offset: const Offset(0, -6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              car.name,
                              style: TextStyle(
                                fontSize: 21,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                                color: pal.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: pal.soft,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              car.brand,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: pal.brand,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${spec.body}  ·  ${fuelOf(car)}  ·  ${gearboxOf(car)}',
                        style: TextStyle(fontSize: 12.5, color: pal.muted),
                      ),
                      const SizedBox(height: 14),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        alignment: Alignment.topCenter,
                        child: Text(
                          spec.about,
                          maxLines: expanded ? null : 3,
                          overflow: expanded
                              ? TextOverflow.visible
                              : TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.8,
                            color: pal.muted,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => expanded = !expanded),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            expanded ? 'کمتر' : 'بیشتر',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: pal.brand,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _Heading('ویژگی‌ها'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _FeatureTile(
                              icon: Icons.event_seat_rounded,
                              label: 'ظرفیت',
                              value: faDigits('${spec.seats}'),
                              unit: 'سرنشین',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _FeatureTile(
                              icon: Icons.speed_rounded,
                              label: 'حداکثر سرعت',
                              value: faDigits('${spec.topSpeed}'),
                              unit: 'km/h',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _FeatureTile(
                              icon: Icons.bolt_rounded,
                              label: 'قدرت موتور',
                              value: faDigits('${spec.power}'),
                              unit: 'اسب‌بخار',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _Heading('مشخصات'),
                      const SizedBox(height: 10),
                      _SpecList(
                        rows: [
                          ('موتور', spec.engine),
                          ('گیربکس', gearboxOf(car)),
                          ('سوخت', fuelOf(car)),
                          ('نوع بدنه', spec.body),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _PricePanel(car: car, percent: percent),
                      const SizedBox(height: 14),
                      Text(
                        'مشخصات و قیمت‌ها نمونه هستند و فقط برای نمایش‌اند. '
                        'نرخ ۸ آبان ۱۴۰۵.',
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.6,
                          color: pal.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // top bar over the photo
          Positioned(
            top: pad.top + 8,
            left: 16,
            right: 16,
            child: Row(
              children: [
                _GlassButton(
                  icon: Icons.arrow_forward_rounded,
                  onTap: () => Navigator.maybePop(context),
                ),
                const Expanded(
                  child: Center(
                    child: Text(
                      'جزئیات خودرو',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                ValueListenableBuilder<Set<String>>(
                  valueListenable: favorites,
                  builder: (context, set, _) {
                    final on = set.contains(widget.car.id);
                    return _GlassButton(
                      icon: on ? Icons.star_rounded : Icons.star_outline_rounded,
                      onTap: () => toggleFavorite(widget.car.id),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _GlassButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.35),
          border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;

  const _Heading(this.text);

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Text(
      text,
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: pal.ink,
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;

  const _FeatureTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: pal.soft.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(12),
              boxShadow: pal.shadow.take(2).toList(),
            ),
            child: Icon(icon, size: 18, color: pal.brand),
          ),
          const SizedBox(height: 12),
          Text(label, style: TextStyle(fontSize: 10.5, color: pal.muted)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: pal.ink,
                  ),
                ),
                const SizedBox(width: 4),
                Text(unit, style: TextStyle(fontSize: 10.5, color: pal.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecList extends StatelessWidget {
  final List<(String, String)> rows;

  const _SpecList({required this.rows});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: pal.soft.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: pal.border),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  Text(
                    rows[i].$1,
                    style: TextStyle(fontSize: 13, color: pal.muted),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      rows[i].$2,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: pal.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Price information (market vs factory). Where a shop would have a buy
/// button, this shows how far the market price is above the factory price.
class _PricePanel extends StatelessWidget {
  final Car car;
  final int percent;

  const _PricePanel({required this.car, required this.percent});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final end = Color.lerp(pal.brand, pal.accent, 0.4)!;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [pal.brand, end],
        ),
        boxShadow: [
          BoxShadow(
            color: pal.brand.withValues(alpha: 0.30),
            blurRadius: 20,
            spreadRadius: -6,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'قیمت بازار',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: pal.onBrand.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    '${formatPrice(car.market)} $moneyUnit',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: pal.onBrand,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    'کارخانه: ${formatPrice(car.factory)} $moneyUnit',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: pal.onBrand.withValues(alpha: 0.75),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${faDigits('$percent')}٪',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: pal.onBrand,
                  ),
                ),
                Text(
                  'بیشتر از کارخانه',
                  style: TextStyle(
                    fontSize: 9.5,
                    color: pal.onBrand.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
