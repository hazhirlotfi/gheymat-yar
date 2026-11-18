import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/motion.dart';
import 'core/settings.dart';
import 'core/theme.dart';
import 'core/widgets.dart';
import 'features/account/account_view.dart';
import 'features/account/profile.dart';
import 'features/categories/categories_page.dart';
import 'features/currency/favorites.dart';
import 'features/favorites/favorites_view.dart';
import 'features/search/recents.dart';
import 'features/home/home_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadTheme();
  await loadProfile();
  await loadFavorites();
  await loadSettings();
  await loadRecents();
  runApp(const GheymatYarApp());
}

class GheymatYarApp extends StatelessWidget {
  const GheymatYarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'قیمت‌یار',
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: mode,
          themeAnimationDuration: const Duration(milliseconds: 260),
          builder: (context, child) {
            final pal = context.colors;
            final dark = pal.brightness == Brightness.dark;
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: dark
                    ? Brightness.light
                    : Brightness.dark,
                statusBarBrightness: dark ? Brightness.dark : Brightness.light,
                systemNavigationBarColor: pal.bg,
                systemNavigationBarIconBrightness: dark
                    ? Brightness.light
                    : Brightness.dark,
              ),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: ValueListenableBuilder<double>(
                  valueListenable: textScale,
                  builder: (context, scale, _) {
                    final system = MediaQuery.textScalerOf(context).scale(1);
                    return MediaQuery(
                      data: MediaQuery.of(
                        context,
                      ).copyWith(textScaler: TextScaler.linear(system * scale)),
                      child: child!,
                    );
                  },
                ),
              ),
            );
          },
          home: const HomePage(),
        );
      },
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

  Widget get body {
    switch (index) {
      case 1:
        return CategoriesView(onBack: () => setState(() => index = 0));
      case 2:
        return const FavoritesView();
      case 3:
        return const AccountView();
      default:
        return HomeView(onSeeAll: () => setState(() => index = 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Backdrop(
        child: AnimatedSwitcher(
          duration: kPage,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(key: ValueKey(index), child: body),
        ),
      ),
      bottomNavigationBar: _NavBar(
        index: index,
        onSelected: (i) {
          setState(() => index = i);
        },
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelected;

  const _NavBar({required this.index, required this.onSelected});

  static const items = [
    (Icons.home_rounded, 'خانه'),
    (Icons.grid_view_rounded, 'دسته‌بندی‌ها'),
    (Icons.star_rounded, 'علاقه‌مندی‌ها'),
    (Icons.person_rounded, 'پروفایل'),
  ];

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: pal.card,
            borderRadius: BorderRadius.circular(28),
            boxShadow: pal.shadow,
          ),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavItem(
                    icon: items[i].$1,
                    label: items[i].$2,
                    selected: i == index,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final color = selected ? pal.brand : pal.muted;

    return AnimatedContainer(
      duration: kFast,
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: selected ? pal.soft : Colors.transparent,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: selected ? 1.12 : 1.0,
                  duration: kFast,
                  curve: Curves.easeOutBack,
                  child: Icon(icon, size: 26, color: color),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: color,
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
