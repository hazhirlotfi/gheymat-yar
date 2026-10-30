import 'package:flutter/material.dart';

import '../../main.dart';
import '../mobile/mobile_page.dart';

class Category {
  final IconData icon;
  final String name;
  final String hint;
  final WidgetBuilder? page;

  const Category(this.icon, this.name, this.hint, {this.page});
}

Widget _mobilePage(BuildContext context) => const MobilePage();

const allCategories = [
  Category(Icons.currency_exchange_rounded, 'ارز', 'دلار، یورو، درهم، لیر'),
  Category(Icons.toll_rounded, 'طلا و سکه', 'طلای ۱۸ عیار، سکه امامی، نیم‌سکه'),
  Category(Icons.directions_car_rounded, 'خودرو', 'داخلی و وارداتی، صفر و کارکرده'),
  Category(
    Icons.smartphone_rounded,
    'موبایل',
    'سامسونگ، اپل، شیائومی',
    page: _mobilePage,
  ),
  Category(Icons.currency_bitcoin_rounded, 'ارز دیجیتال', 'بیت‌کوین، اتریوم، تتر'),
  Category(Icons.laptop_rounded, 'لپ‌تاپ', 'ایسوس، لنوو، اپل، اچ‌پی'),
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

class CategoriesView extends StatelessWidget {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'دسته‌بندی‌ها',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'بازارهای پرتراکنش و کالاهای روزمره',
            style: TextStyle(fontSize: 13, color: muted),
          ),
          const SizedBox(height: 20),
          for (final c in allCategories)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CategoryRow(category: c),
            ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final Category category;

  const _CategoryRow({required this.category});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => openCategory(context, category),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: paleGreen,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(category.icon, size: 26, color: green),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      category.hint,
                      style: const TextStyle(fontSize: 12, color: muted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}
