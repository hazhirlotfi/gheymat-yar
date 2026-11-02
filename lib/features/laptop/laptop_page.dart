import 'package:flutter/material.dart';

import '../../core/product.dart';
import '../../core/product_list_page.dart';

const laptops = [
  Product(
    'ایسوس ROG Strix G16 (G615JMR)',
    'i9 14900HX، RTX 5060، ۴۸GB رم، ۴TB',
    759000000,
    'rog_strix_g16.webp',
  ),
  Product(
    'اپل مک‌بوک پرو ۱۴ اینچ',
    'تراشه M5',
    648000000,
    'macbook_pro_14.webp',
  ),
  Product(
    'ایسوس ROG Strix G16 (G614JVR)',
    'i9 14900HX، RTX 4060، ۲۴GB رم، ۲TB',
    604999000,
    'rog_strix_g16.webp',
  ),
  Product(
    'ایسوس ROG Strix G18 (G815JMR)',
    'i7 14650HX، RTX 5060، ۴۴GB رم، ۱TB',
    599000000,
    'rog_strix_g18.webp',
  ),
  Product(
    'اپل مک‌بوک ایر ۱۵ اینچ',
    'تراشه M5',
    537300000,
    'macbook_air_15.webp',
  ),
  Product(
    'لنوو LOQ 15IRX9',
    'i5 13450HX، RTX 3050، ۳۲GB رم، ۱TB',
    355990000,
    'lenovo_loq.webp',
  ),
  Product(
    'اچ‌پی Victus 15 (FA2082WM)',
    'i5 13420H، RTX 4050، ۳۲GB رم، ۱TB',
    318000000,
    'victus_15.webp',
  ),
  Product(
    'ایسوس ExpertBook B3 Flip',
    'Core 5 120U، ۸GB رم، ۲TB، لمسی',
    269000000,
    'expertbook.webp',
  ),
  Product(
    'اچ‌پی Victus 15 (FA2013DX)',
    'i5 13420H، RTX 3050، ۱۶GB رم، ۱TB',
    258000000,
    'victus_15.webp',
  ),
  Product(
    'اچ‌پی Victus 15 (FA2013DX)',
    'i5 13420H، RTX 3050، ۱۶GB رم، ۵۱۲GB',
    245000000,
    'victus_15.webp',
  ),
  Product(
    'اچ‌پی OmniBook 5 (۱۶ اینچ)',
    'Ryzen AI 7 350، ۱۶GB رم، ۵۱۲GB',
    220000000,
    'omnibook_5.webp',
  ),
  Product(
    'ایسوس Vivobook 15 (F1504VA)',
    'Core 7 150U، ۱۶GB رم، ۱TB',
    215000000,
    'vivobook_15.webp',
  ),
  Product(
    'لنوو IdeaPad Slim 3 (15IRH10)',
    'i5 13420H، ۲۴GB رم، ۵۱۲GB',
    213500000,
    'ideapad_slim_3.webp',
  ),
  Product(
    'ایسوس ExpertBook B1 (B1503CVA)',
    'Core 7 150U، ۸GB رم، ۵۱۲GB',
    206000000,
    'expertbook.webp',
  ),
  Product(
    'ایسوس Vivobook 15 (F1504VA)',
    'Core 7 150U، ۱۶GB رم، ۵۱۲GB',
    197000000,
    'vivobook_15.webp',
  ),
  Product(
    'ایسوس Vivobook 15 (X1504VA)',
    'i7 1355U، ۱۶GB رم، ۵۱۲GB',
    185500000,
    'vivobook_15.webp',
  ),
  Product(
    'لنوو V15 G4 IRU',
    'i3 1315U، ۲۴GB رم، ۵۱۲GB',
    161000000,
    'lenovo_v15.webp',
  ),
  Product(
    'اچ‌پی 255R G10',
    'Ryzen 5 7535U، ۱۶GB رم، ۵۱۲GB',
    159000000,
    'hp_255.webp',
  ),
  Product(
    'لنوو V15 G4 IRU',
    'i3 1315U، ۱۶GB رم، ۱TB',
    156999000,
    'lenovo_v15.webp',
  ),
  Product(
    'لنوو IdeaPad Slim 3 (15AMN8)',
    'Ryzen 5، ۸GB رم، ۵۱۲GB، لمسی',
    155900000,
    'ideapad_slim_3.webp',
  ),
  Product(
    'لنوو IdeaPad Slim 3 (15AMN8)',
    'Ryzen 3، ۸GB رم، ۲۵۶GB',
    124699000,
    'ideapad_slim_3.webp',
  ),
  Product(
    'لنوو IdeaPad Slim 3',
    'i3 1315U، ۸GB رم، ۵۱۲GB',
    120499000,
    'ideapad_slim_3.webp',
  ),
  Product(
    'لنوو IdeaPad 1 (15IJL7)',
    'Celeron N4500، ۸GB رم، ۲۵۶GB',
    87000000,
    'ideapad_1.webp',
  ),
];

class LaptopPage extends StatelessWidget {
  const LaptopPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProductListPage(
      title: 'لپ‌تاپ‌ها',
      subtitle: 'نمونه قیمت‌ها، ۶ تا ۸ آبان ۱۴۰۵',
      imageDir: 'laptops',
      products: laptops,
    );
  }
}
