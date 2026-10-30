import 'package:flutter/material.dart';

import '../../main.dart';

class Phone {
  final String name;
  final String variant;
  final int price;
  final String image;

  const Phone(this.name, this.variant, this.price, this.image);
}

const phones = [
  Phone('سامسونگ گلکسی A56', '۲۵۶ گیگابایت', 117000000, 'a56.png'),
  Phone('شیائومی ردمی نوت ۱۴', '۲۵۶ گیگابایت', 83000000, 'redmi_note_14.png'),
  Phone('آیفون ۱۶', '۱۲۸ گیگابایت، نات اکتیو', 222090000, 'iphone_16.png'),
  Phone('سامسونگ گلکسی S24 FE', '۲۵۶ گیگابایت', 229000000, 's24_fe.png'),
  Phone('سامسونگ گلکسی S25 FE', '۲۵۶ گیگابایت', 237500000, 's25_fe.png'),
  Phone('سامسونگ گلکسی S25 اولترا', '۲۵۶ گیگابایت', 386000000, 's25_ultra.png'),
  Phone('سامسونگ گلکسی S26 اولترا', '۲۵۶ گیگابایت', 550000000, 's26_ultra.png'),
  Phone(
    'شیائومی ردمی نوت ۱۴ پرو',
    '۲۵۶ گیگابایت',
    114000000,
    'redmi_note_14_pro.png',
  ),
  Phone('شیائومی ردمی ۱۵C', '۲۵۶ گیگابایت', 69000000, 'redmi_15c.png'),
  Phone('شیائومی پوکو C71', '۱۲۸ گیگابایت', 47000000, 'poco_c71.png'),
];

String formatPrice(int n) {
  const digits = '۰۱۲۳۴۵۶۷۸۹';
  final grouped = n.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '٬',
  );
  return grouped
      .split('')
      .map((c) => digits.contains(c) || c == '٬' ? c : digits[int.parse(c)])
      .join();
}

class MobilePage extends StatelessWidget {
  const MobilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'موبایل‌ها',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(24),
        itemCount: phones.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (_, i) => _PhoneCard(phone: phones[i]),
      ),
    );
  }
}

class _PhoneCard extends StatelessWidget {
  final Phone phone;

  const _PhoneCard({required this.phone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
        boxShadow: cardShadow,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: Image.asset(
              'assets/images/phones/${phone.image}',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stack) =>
                  const Icon(Icons.smartphone_rounded, size: 44, color: green),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  phone.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  phone.variant,
                  style: const TextStyle(fontSize: 12, color: muted),
                ),
                const SizedBox(height: 8),
                Text(
                  '${formatPrice(phone.price)} تومان',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: green,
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
