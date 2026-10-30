import 'package:flutter/material.dart';

import 'features/categories/categories_page.dart';

void main() => runApp(const GheymatYarApp());

const bg = Color(0xFFFAFBFC);
const card = Color(0xFFFFFFFF);
const border = Color(0xFFE9ECEA);
const green = Color(0xFF174B35);
const paleGreen = Color(0xFFEAF3ED);
const mutedGreen = Color(0xFF75A987);
const ink = Color(0xFF202923);
const muted = Color(0xFF737B75);
const profit = Color(0xFF207443);
const loss = Color(0xFFB7473D);

class GheymatYarApp extends StatelessWidget {
  const GheymatYarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'قیمت‌یار',
      theme: ThemeData(
        fontFamily: 'Vazirmatn',
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
      ),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int index = 0;

  static const quick = [
    (Icons.compare_arrows_rounded, 'مقایسه محصولات'),
    (Icons.favorite_rounded, 'علاقه‌مندی‌ها'),
    (Icons.history_rounded, 'آخرین جستجوها'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: index == 1
          ? const CategoriesView()
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const _Header(),
                  const SizedBox(height: 32),
                  const Text(
                    'دنبال چی می‌گردی؟',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _SearchBar(),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'دسته‌بندی‌ها',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: ink,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => index = 1),
                        child: const Text(
                          'مشاهده همه ‹',
                          style: TextStyle(
                            color: green,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.05,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (final c in allCategories.take(6))
                        _Tile(
                          icon: c.icon,
                          label: c.name,
                          size: 26,
                          onTap: () => openCategory(context, c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'دسترسی سریع',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      for (var i = 0; i < quick.length; i++) ...[
                        if (i > 0) const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 78,
                            child: _Tile(
                              icon: quick[i].$1,
                              label: quick[i].$2,
                              size: 22,
                              small: true,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: border)),
        ),
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) {
            if (i < 2) setState(() => index = i);
          },
          backgroundColor: card,
          elevation: 0,
          indicatorColor: paleGreen,
          surfaceTintColor: Colors.transparent,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_rounded),
              selectedIcon: Icon(Icons.home_rounded, color: green),
              label: 'خانه',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_rounded),
              selectedIcon: Icon(Icons.grid_view_rounded, color: green),
              label: 'دسته‌بندی‌ها',
            ),
            NavigationDestination(
              icon: Icon(Icons.compare_arrows_rounded),
              selectedIcon: Icon(Icons.compare_arrows_rounded, color: green),
              label: 'مقایسه',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_rounded),
              selectedIcon: Icon(Icons.person_rounded, color: green),
              label: 'حساب کاربری',
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.sell_rounded, color: green, size: 32),
        const SizedBox(width: 8),
        const Text(
          'قیمت‌یار',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
        const Spacer(),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: const Icon(Icons.person_rounded, color: ink),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: InputDecoration(
        hintText: 'نام محصول را جستجو کن...',
        hintStyle: const TextStyle(color: muted, fontSize: 14),
        prefixIcon: const Icon(Icons.search_rounded, color: muted),
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.symmetric(vertical: 20),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: green, width: 1.5),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final double size;
  final bool small;
  final VoidCallback? onTap;

  const _Tile({
    required this.icon,
    required this.label,
    required this.size,
    this.small = false,
    this.onTap,
  });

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
        onTap: onTap ?? () {},
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: size + 18,
              height: size + 18,
              decoration: BoxDecoration(
                color: paleGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: size, color: green),
            ),
            SizedBox(height: small ? 6 : 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: small ? 11 : 12, color: ink),
            ),
          ],
        ),
      ),
    );
  }
}
