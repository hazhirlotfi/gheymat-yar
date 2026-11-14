import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/search_text.dart';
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

  /// File name (no extension) in assets/images/categories/, or null while the
  /// category has no photo yet.
  final String? photo;

  const Category(this.icon, this.name, this.hint, {this.page, this.photo});
}

/// Photo layer for a category card: a blue-toned, transparent picture that
/// fades out towards the text side. Without a file it shows [fallback].
class CategoryPhoto extends StatelessWidget {
  final String name;
  final Alignment alignment;

  /// Shown when the photo file doesn't exist yet.
  final Widget fallback;

  const CategoryPhoto({
    super.key,
    required this.name,
    this.alignment = Alignment.centerLeft,
    this.fallback = const SizedBox.shrink(),
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/categories/$name.webp',
      fit: BoxFit.cover,
      alignment: alignment,
      cacheWidth: 720,
      errorBuilder: (context, error, stack) => fallback,
    );
  }
}

Widget _mobilePage(BuildContext context) => MobilePage();

Widget _laptopPage(BuildContext context) => LaptopPage();

Widget _currencyPage(BuildContext context) => CurrencyPage();

Widget _carsPage(BuildContext context) => CarsPage();

const allCategories = [
  Category(
    Icons.currency_exchange_rounded,
    'ارز، طلا و رمزارز',
    'دلار، یورو، طلا، سکه، بیت‌کوین، تتر',
    photo: 'currency',
    page: _currencyPage,
  ),
  Category(
    Icons.directions_car_rounded,
    'خودرو و موتورسیکلت',
    'ایران‌خودرو، سایپا، قیمت بازار و کارخانه',
    page: _carsPage,
    photo: 'cars',
  ),
  Category(
    Icons.smartphone_rounded,
    'موبایل',
    'سامسونگ، اپل، شیائومی',
    page: _mobilePage,
    photo: 'mobile',
  ),
  Category(
    Icons.laptop_rounded,
    'لپ‌تاپ و کامپیوتر',
    'ایسوس، لنوو، اپل، اچ‌پی',
    page: _laptopPage,
    photo: 'laptop',
  ),
  Category(
    Icons.kitchen_rounded,
    'لوازم خانگی',
    'یخچال، لباسشویی، تلویزیون',
    photo: 'appliances',
  ),
  Category(
    Icons.devices_other_rounded,
    'گجت و سرگرمی',
    'کنسول، ساعت هوشمند، هدفون',
    photo: 'gadgets',
  ),
  Category(
    Icons.shopping_basket_rounded,
    'مواد غذایی',
    'برنج، روغن، گوشت، لبنیات',
    photo: 'food',
  ),
];

void openCategory(BuildContext context, Category c) {
  final page = c.page;
  if (page == null) return;
  Navigator.push(context, softRoute(page));
}

/// Two neighbouring blues, alternating down the list: a calm, even rhythm.
/// (Same order as [allCategories].)
/// Shared with the home page so both screens use the same colours.
/// Text on top is always white, so every pair is kept dark enough to read.
const categoryDecks = <(Color, Color)>[
  (Color(0xFF0A2472), Color(0xFF1D4ED8)), // royal
  (Color(0xFF0A3A9E), Color(0xFF1F6BFF)), // azure
  (Color(0xFF0A2472), Color(0xFF1D4ED8)),
  (Color(0xFF0A3A9E), Color(0xFF1F6BFF)),
  (Color(0xFF0A2472), Color(0xFF1D4ED8)),
  (Color(0xFF0A3A9E), Color(0xFF1F6BFF)),
  (Color(0xFF0A2472), Color(0xFF1D4ED8)),
  (Color(0xFF0A3A9E), Color(0xFF1F6BFF)),
];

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
    final pal = context.colors;
    final items = allCategories
        .where((c) => matchesQuery('${c.name} ${c.hint}', query))
        .toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          Row(
            children: [
              const LogoMark(size: 38),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'دسته‌بندی‌ها',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: pal.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'بازارهای پرتراکنش و کالاهای روزمره',
                      style: TextStyle(fontSize: 13, color: pal.muted),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: widget.onBack,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: pal.card,
                    boxShadow: pal.shadow,
                  ),
                  child: Icon(Icons.arrow_forward_rounded, color: pal.primary),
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
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'موردی پیدا نشد',
                  style: TextStyle(fontSize: 14, color: pal.muted),
                ),
              ),
            )
          else
            ...[
              for (final (i, c) in items.indexed)
                Padding(
                  key: ValueKey(c.name),
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Reveal(
                    delay: Duration(milliseconds: 40 * i),
                    child: _DeckCard(
                      category: c,
                      colors: categoryDecks[allCategories.indexOf(c) % categoryDecks.length],
                    ),
                  ),
                ),
            ],
        ],
      ),
    );
  }
}

/// Full-width gradient banner: headline, a pill chip and a glassy icon tile
/// with the category photo bleeding in from the side. Presses in slightly
/// when touched.
class _DeckCard extends StatefulWidget {
  final Category category;
  final (Color, Color) colors;

  const _DeckCard({required this.category, required this.colors});

  @override
  State<_DeckCard> createState() => _DeckCardState();
}

class _DeckCardState extends State<_DeckCard> {
  bool _down = false;

  void _press(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  void _open() {
    final c = widget.category;
    if (c.page != null) {
      openCategory(context, c);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(content: Text('این بخش به‌زودی اضافه می‌شود')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.category;
    final (from, to) = widget.colors;
    final ready = c.page != null;
    final white = Colors.white;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _press(true),
      onTapUp: (_) => _press(false),
      onTapCancel: () => _press(false),
      onTap: _open,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 3,
                offset: const Offset(0, 1.5),
              ),
              BoxShadow(
                color: to.withValues(alpha: 0.38),
                blurRadius: 20,
                spreadRadius: -6,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [from, to],
                      ),
                    ),
                  ),
                ),
                // soft light bloom in the corner
                PositionedDirectional(
                  start: -50,
                  top: -80,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          white.withValues(alpha: 0.22),
                          white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                if (c.photo != null)
                  // blue-toned photo bleeding in from the end edge
                  Positioned.fill(
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerEnd,
                      widthFactor: 0.6,
                      child: CategoryPhoto(
                        name: c.photo!,
                        fallback: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(end: 16),
                            child: _GlassTile(icon: c.icon),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                // glass tile with the crisp icon
                PositionedDirectional(
                  end: 16,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: white.withValues(alpha: 0.30),
                        ),
                      ),
                      child: Icon(c.icon, size: 38, color: white),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    18,
                    16,
                    c.photo != null ? 140 : 104,
                    16,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 84),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 19,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          c.hint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: white.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _Chip(ready: ready, color: to),
                      ],
                    ),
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

class _Chip extends StatelessWidget {
  final bool ready;
  final Color color;

  const _Chip({required this.ready, required this.color});

  @override
  Widget build(BuildContext context) {
    final fg = ready ? color : Colors.white;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: ready ? Colors.white : Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            ready ? 'مشاهده قیمت‌ها' : 'به‌زودی',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            ready ? Icons.arrow_back_rounded : Icons.schedule_rounded,
            size: 14,
            color: fg,
          ),
        ],
      ),
    );
  }
}

class _CartArt extends StatelessWidget {
  const _CartArt();

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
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
                color: pal.accent.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Icon(Icons.shopping_cart_rounded, size: 66, color: pal.brand),
          Positioned(
            top: 2,
            child: Icon(Icons.sell_rounded, size: 28, color: pal.ink),
          ),
        ],
      ),
    );
  }
}

/// Frosted square with the category icon, shown while a category has no photo.
class _GlassTile extends StatelessWidget {
  final IconData icon;

  const _GlassTile({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
      ),
      child: Icon(icon, size: 38, color: Colors.white),
    );
  }
}
