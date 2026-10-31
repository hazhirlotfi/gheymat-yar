import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../cars/cars_page.dart';
import '../currency/currency_page.dart';
import '../laptop/laptop_page.dart';
import '../mobile/mobile_page.dart';

class Category {
  final IconData icon;
  final String name;
  final String hint;
  final WidgetBuilder? page;

  const Category(this.icon, this.name, this.hint, {this.page});
}

Widget _mobilePage(BuildContext context) => const MobilePage();

Widget _laptopPage(BuildContext context) => const LaptopPage();

Widget _currencyPage(BuildContext context) => const CurrencyPage();

Widget _carsPage(BuildContext context) => const CarsPage();

const allCategories = [
  Category(
    Icons.currency_exchange_rounded,
    'ارز و ارز دیجیتال',
    'دلار، یورو، تتر، بیت‌کوین',
    page: _currencyPage,
  ),
  Category(Icons.toll_rounded, 'طلا و سکه', 'طلای ۱۸ عیار، سکه امامی، نیم‌سکه'),
  Category(
    Icons.directions_car_rounded,
    'خودرو',
    'ایران‌خودرو، سایپا، قیمت بازار و کارخانه',
    page: _carsPage,
  ),
  Category(
    Icons.smartphone_rounded,
    'موبایل',
    'سامسونگ، اپل، شیائومی',
    page: _mobilePage,
  ),
  Category(
    Icons.laptop_rounded,
    'لپ‌تاپ',
    'ایسوس، لنوو، اپل، اچ‌پی',
    page: _laptopPage,
  ),
  Category(Icons.apartment_rounded, 'مسکن', 'آپارتمان، زمین، اجاره'),
  Category(Icons.kitchen_rounded, 'لوازم خانگی', 'یخچال، لباسشویی، تلویزیون'),
  Category(Icons.memory_rounded, 'کامپیوتر و قطعات', 'کارت گرافیک، رم، SSD، پردازنده'),
  Category(Icons.cable_rounded, 'لوازم جانبی و قطعات موبایل', 'قاب، شارژر، باتری، ال‌سی‌دی'),
  Category(Icons.two_wheeler_rounded, 'موتورسیکلت', 'هندا، پالس، اسکوتر'),
  Category(Icons.sports_esports_rounded, 'کنسول و بازی', 'پلی‌استیشن، ایکس‌باکس، بازی'),
  Category(Icons.headphones_rounded, 'هدفون و صوتی', 'ایرپاد، هدست، اسپیکر'),
  Category(Icons.watch_rounded, 'ساعت هوشمند', 'اپل‌واچ، سامسونگ، شیائومی'),
  Category(Icons.shopping_basket_rounded, 'مواد غذایی', 'برنج، روغن، گوشت، لبنیات'),
];

void openCategory(BuildContext context, Category c) {
  final page = c.page;
  if (page == null) return;
  Navigator.push(context, MaterialPageRoute(builder: page));
}

class CategoriesView extends StatefulWidget {
  final VoidCallback onBack;

  const CategoriesView({super.key, required this.onBack});

  @override
  State<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<CategoriesView> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final q = query.trim();
    final items = allCategories
        .where((c) => c.name.contains(q) || c.hint.contains(q))
        .toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          Row(
            children: [
              const LogoMark(size: 38),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'دسته‌بندی‌ها',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: green,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'بازارهای پرتراکنش و کالاهای روزمره',
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: widget.onBack,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: card,
                    boxShadow: softShadow,
                  ),
                  child: const Icon(Icons.arrow_forward_rounded, color: green),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: SearchPill(
                  hint: 'جستجو در دسته‌بندی‌ها...',
                  onChanged: (v) => setState(() => query = v),
                ),
              ),
              const SizedBox(width: 8),
              const _CartArt(),
            ],
          ),
          const SizedBox(height: 22),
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
            GridView(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 92,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final c in items) _CategoryCard(category: c),
                if (items.length.isOdd) const _CityArt(),
              ],
            ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;

  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: softShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => openCategory(context, category),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: paleGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(category.icon, size: 28, color: green),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        category.hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, color: muted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left_rounded, color: muted, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CartArt extends StatelessWidget {
  const _CartArt();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 86,
      height: 86,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 4,
            child: Container(
              width: 70,
              height: 16,
              decoration: BoxDecoration(
                color: mutedGreen.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const Icon(Icons.shopping_cart_rounded, size: 66, color: green),
          const Positioned(
            top: 2,
            child: Icon(Icons.sell_rounded, size: 28, color: ink),
          ),
        ],
      ),
    );
  }
}

class _CityArt extends StatelessWidget {
  const _CityArt();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Icon(
        Icons.location_city_rounded,
        size: 84,
        color: mutedGreen.withValues(alpha: 0.5),
      ),
    );
  }
}
