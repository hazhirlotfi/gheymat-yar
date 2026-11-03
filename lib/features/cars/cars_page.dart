import 'package:flutter/material.dart';

import '../../core/product.dart';
import '../../core/search_text.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'cars.dart';

class CarsPage extends StatefulWidget {
  const CarsPage({super.key});

  @override
  State<CarsPage> createState() => _CarsPageState();
}

class _CarsPageState extends State<CarsPage> {
  static const brands = ['همه', ikco, saipa];

  int brand = 0;
  String query = '';

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final items = cars
        .where(
          (c) =>
              (brand == 0 || c.brand == brands[brand]) &&
              matchesQuery('${c.name} ${c.brand}', query),
        )
        .toList();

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
        padding: EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Text(
            'خودروهای ایرانی، قیمت بازار و کارخانه',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: pal.primary,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'نرخ نمونه، ۸ آبان ۱۴۰۵',
            style: TextStyle(fontSize: 12, color: pal.muted),
          ),
          SizedBox(height: 18),
          SearchPill(
            hint: 'جستجوی خودرو (برند، مدل)...',
            onChanged: (v) => setState(() => query = v),
          ),
          SizedBox(height: 14),
          SegmentedTabs(
            labels: brands,
            index: brand,
            onChanged: (i) => setState(() => brand = i),
          ),
          SizedBox(height: 18),
          if (items.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'موردی پیدا نشد',
                  style: TextStyle(fontSize: 14, color: pal.muted),
                ),
              ),
            )
          else
            for (var i = 0; i < items.length; i += 2)
              Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _CarCard(car: items[i])),
                    SizedBox(width: 12),
                    Expanded(
                      child: i + 1 < items.length
                          ? _CarCard(car: items[i + 1])
                          : SizedBox(),
                    ),
                  ],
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
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: pal.shadow,
      ),
      child: Column(
        children: [
          SizedBox(
            height: 90,
            width: double.infinity,
            child: Image.asset(
              'assets/images/cars/${car.image}',
              fit: BoxFit.contain,
              cacheWidth: 480,
              errorBuilder: (context, error, stack) => Container(
                decoration: BoxDecoration(
                  color: pal.soft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.directions_car_rounded,
                  size: 44,
                  color: pal.accent,
                ),
              ),
            ),
          ),
          SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: Center(
              child: Text(
                car.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: pal.ink,
                ),
              ),
            ),
          ),
          Text(car.brand, style: TextStyle(fontSize: 11, color: pal.muted)),
          SizedBox(height: 8),
          Text('قیمت بازار', style: TextStyle(fontSize: 10.5, color: pal.muted)),
          Text(
            '${formatShort(car.market)} تومان',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: pal.ink,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'کارخانه: ${formatShort(car.factory)} تومان',
              style: TextStyle(fontSize: 11, color: pal.muted),
            ),
          ),
          SizedBox(height: 6),
          SizedBox(
            height: 22,
            child: car.change == null
                ? null
                : Center(child: ChangeChip(car.change)),
          ),
          SizedBox(height: 10),
          Material(
            color: pal.soft,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _showDetails(context, car),
              child: SizedBox(
                height: 40,
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'مشاهده جزئیات',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: pal.primary,
                      ),
                    ),
                    Icon(Icons.chevron_left_rounded, size: 18, color: pal.primary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void _showDetails(BuildContext context, Car car) {
  final pal = context.colors;
  showModalBottomSheet(
    context: context,
    backgroundColor: pal.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _CarSheet(car: car),
  );
}

class _CarSheet extends StatelessWidget {
  final Car car;

  const _CarSheet({required this.car});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final gap = car.market - car.factory;
    final percent = (gap / car.factory * 100).round();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 14, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
            SizedBox(height: 18),
            Text(
              car.name,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: pal.ink,
              ),
            ),
            SizedBox(height: 2),
            Text(car.brand, style: TextStyle(fontSize: 12, color: pal.muted)),
            SizedBox(height: 18),
            _SheetRow('قیمت بازار', '${formatPrice(car.market)} تومان'),
            _SheetRow('قیمت کارخانه', '${formatPrice(car.factory)} تومان'),
            _SheetRow(
              'اختلاف',
              '${formatPrice(gap)} تومان (${faDigits('$percent')}٪ بیشتر از کارخانه)',
            ),
            SizedBox(height: 10),
            Text(
              'قیمت‌ها نمونه و مربوط به ۸ آبان ۱۴۰۵ است.',
              style: TextStyle(fontSize: 11, color: pal.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetRow extends StatelessWidget {
  final String label;
  final String value;

  const _SheetRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: pal.muted)),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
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
    );
  }
}
