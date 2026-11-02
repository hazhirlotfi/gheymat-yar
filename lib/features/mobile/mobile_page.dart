import 'package:flutter/material.dart';

import '../../core/product.dart';
import '../../core/product_list_page.dart';

const phones = [
  Product('سامسونگ گلکسی A56', '۲۵۶ گیگابایت', 117000000, 'a56.webp'),
  Product('شیائومی ردمی نوت ۱۴', '۲۵۶ گیگابایت', 83000000, 'redmi_note_14.webp'),
  Product('آیفون ۱۶', '۱۲۸ گیگابایت، نات اکتیو', 222090000, 'iphone_16.webp'),
  Product('سامسونگ گلکسی S24 FE', '۲۵۶ گیگابایت', 229000000, 's24_fe.webp'),
  Product('سامسونگ گلکسی S25 FE', '۲۵۶ گیگابایت', 237500000, 's25_fe.webp'),
  Product('سامسونگ گلکسی S25 اولترا', '۲۵۶ گیگابایت', 386000000, 's25_ultra.webp'),
  Product('سامسونگ گلکسی S26 اولترا', '۲۵۶ گیگابایت', 550000000, 's26_ultra.webp'),
  Product(
    'شیائومی ردمی نوت ۱۴ پرو',
    '۲۵۶ گیگابایت',
    114000000,
    'redmi_note_14_pro.webp',
  ),
  Product('شیائومی ردمی ۱۵C', '۲۵۶ گیگابایت', 69000000, 'redmi_15c.webp'),
  Product('شیائومی پوکو C71', '۱۲۸ گیگابایت', 47000000, 'poco_c71.webp'),
];

class MobilePage extends StatelessWidget {
  const MobilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProductListPage(
      title: 'موبایل‌ها',
      subtitle: 'نمونه قیمت‌ها، ۶ و ۷ آبان ۱۴۰۵',
      imageDir: 'phones',
      products: phones,
    );
  }
}
