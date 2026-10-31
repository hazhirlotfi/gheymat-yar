import 'package:flutter/material.dart';

import '../../core/product.dart';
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
    final q = query.trim();
    final items = cars
        .where(
          (c) =>
              (brand == 0 || c.brand == brands[brand]) &&
              (c.name.contains(q) || c.brand.contains(q)),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'خودروها',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: green,
          ),
        ),
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          const Text(
            'خودروهای ایرانی، قیمت بازار و کارخانه',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: green,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'نرخ نمونه، ۸ آبان ۱۴۰۵',
            style: TextStyle(fontSize: 12, color: muted),
          ),
          const SizedBox(height: 18),
          SearchPill(
            hint: 'جستجوی خودرو (برند، مدل)...',
            onChanged: (v) => setState(() => query = v),
          ),
          const SizedBox(height: 14),
          SegmentedTabs(
            labels: brands,
            index: brand,
            onChanged: (i) => setState(() => brand = i),
          ),
          const SizedBox(height: 18),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'موردی پیدا نشد',
                  style: TextStyle(fontSize: 14, color: muted),
                ),
              ),
            )
          else
            for (var i = 0; i < items.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _CarCard(car: items[i])),
                    const SizedBox(width: 12),
                    Expanded(
                      child: i + 1 < items.length
                          ? _CarCard(car: items[i + 1])
                          : const SizedBox(),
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: softShadow,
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
                  color: paleGreen,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.directions_car_rounded,
                  size: 44,
                  color: mutedGreen,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: Center(
              child: Text(
                car.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
            ),
          ),
          Text(car.brand, style: const TextStyle(fontSize: 11, color: muted)),
          const SizedBox(height: 8),
          const Text('قیمت بازار', style: TextStyle(fontSize: 10.5, color: muted)),
          Text(
            '${formatShort(car.market)} تومان',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'کارخانه: ${formatShort(car.factory)} تومان',
              style: const TextStyle(fontSize: 11, color: muted),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 22,
            child: car.change == null
                ? null
                : Center(child: ChangeChip(car.change)),
          ),
          const SizedBox(height: 10),
          Material(
            color: paleGreen,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _showDetails(context, car),
              child: const SizedBox(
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
                        color: green,
                      ),
                    ),
                    Icon(Icons.chevron_left_rounded, size: 18, color: green),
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
  showModalBottomSheet(
    context: context,
    backgroundColor: card,
    shape: const RoundedRectangleBorder(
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
    final gap = car.market - car.factory;
    final percent = (gap / car.factory * 100).round();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              car.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(car.brand, style: const TextStyle(fontSize: 12, color: muted)),
            const SizedBox(height: 18),
            _SheetRow('قیمت بازار', '${formatPrice(car.market)} تومان'),
            _SheetRow('قیمت کارخانه', '${formatPrice(car.factory)} تومان'),
            _SheetRow(
              'اختلاف',
              '${formatPrice(gap)} تومان (${faDigits('$percent')}٪ بیشتر از کارخانه)',
            ),
            const SizedBox(height: 10),
            const Text(
              'قیمت‌ها نمونه و مربوط به ۸ آبان ۱۴۰۵ است.',
              style: TextStyle(fontSize: 11, color: muted),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: muted)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
