import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/motion.dart';
import '../../core/product.dart';
import '../../core/search_text.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../cars/cars.dart';
import '../cars/cars_page.dart';
import '../currency/currency_page.dart';
import '../currency/rates.dart';
import '../laptop/laptop_page.dart';
import '../mobile/mobile_page.dart';
import 'recents.dart';

enum _Section { phone, laptop, car, rate }

enum _Sort { relevance, cheapest, priciest }

class _Item {
  final _Section section;
  final String title;
  final String subtitle;
  final int price;
  final String priceNote;
  final String? image;
  final IconData icon;
  final String keywords;

  const _Item({
    required this.section,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.icon,
    this.priceNote = '',
    this.image,
    this.keywords = '',
  });

  String get haystack => '$title $subtitle $keywords';
}

const _sectionNames = {
  _Section.phone: 'موبایل',
  _Section.laptop: 'لپ‌تاپ',
  _Section.car: 'خودرو',
  _Section.rate: 'ارز و طلا',
};

List<_Item> _buildIndex() {
  return [
    for (final p in phones)
      _Item(
        section: _Section.phone,
        title: p.name,
        subtitle: p.variant,
        price: p.price,
        image: 'assets/images/phones/${p.image}',
        icon: Icons.smartphone_rounded,
        keywords: 'موبایل گوشی تلفن همراه',
      ),
    for (final p in laptops)
      _Item(
        section: _Section.laptop,
        title: p.name,
        subtitle: p.variant,
        price: p.price,
        image: 'assets/images/laptops/${p.image}',
        icon: Icons.laptop_rounded,
        keywords: 'لپ تاپ لپتاپ نوت بوک کامپیوتر',
      ),
    for (final c in cars)
      _Item(
        section: _Section.car,
        title: c.name,
        subtitle: c.brand,
        price: c.market,
        priceNote: 'قیمت بازار',
        image: 'assets/images/cars/${c.image}',
        icon: Icons.directions_car_rounded,
        keywords: 'خودرو ماشین سواری',
      ),
    for (final r in [...fiatRates, ...cryptoRates, ...goldRates])
      _Item(
        section: _Section.rate,
        title: r.name,
        subtitle: '${r.code} • ${r.kind}',
        price: r.price,
        icon: r.icon ?? Icons.currency_exchange_rounded,
        keywords: 'ارز طلا سکه رمزارز قیمت',
      ),
  ];
}

class SearchPage extends StatefulWidget {
  /// Opens the filter sheet right away (used by the tune button on home).
  final bool openFilters;

  const SearchPage({super.key, this.openFilters = false});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const _chips = ['همه', 'موبایل', 'لپ‌تاپ', 'خودرو', 'ارز و طلا'];
  static const _chipSections = [
    null,
    _Section.phone,
    _Section.laptop,
    _Section.car,
    _Section.rate,
  ];

  final _index = _buildIndex();
  final controller = TextEditingController();
  int chip = 0;
  _Sort sort = _Sort.relevance;
  double? minM; // million toman
  double? maxM;

  int get activeFilters =>
      (sort != _Sort.relevance ? 1 : 0) +
      (minM != null || maxM != null ? 1 : 0);

  @override
  void initState() {
    super.initState();
    if (widget.openFilters) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openFilters());
    }
  }

  @override
  void dispose() {
    addRecent(controller.text);
    controller.dispose();
    super.dispose();
  }

  List<_Item> get results {
    final section = _chipSections[chip];
    final q = controller.text;
    final out = _index.where((it) {
      if (section != null && it.section != section) return false;
      if (minM != null && it.price < minM! * 1000000) return false;
      if (maxM != null && it.price > maxM! * 1000000) return false;
      return matchesQuery(it.haystack, q);
    }).toList();

    switch (sort) {
      case _Sort.cheapest:
        out.sort((a, b) => a.price.compareTo(b.price));
      case _Sort.priciest:
        out.sort((a, b) => b.price.compareTo(a.price));
      case _Sort.relevance:
        final nq = normalizeFa(q);
        if (nq.isNotEmpty) {
          // Title matches first, then everything else; stable otherwise.
          int rank(_Item it) {
            final t = normalizeFa(it.title);
            if (t.startsWith(nq)) return 0;
            if (nq.split(' ').every(t.contains)) return 1;
            return 2;
          }

          final ranked = [for (final it in out) (rank(it), it)];
          ranked.sort((a, b) => a.$1.compareTo(b.$1));
          return [for (final r in ranked) r.$2];
        }
    }
    return out;
  }

  void _openItem(_Item it) {
    addRecent(controller.text);
    final Widget page = switch (it.section) {
      _Section.phone => const MobilePage(),
      _Section.laptop => const LaptopPage(),
      _Section.car => const CarsPage(),
      _Section.rate => const CurrencyPage(),
    };
    Navigator.push(context, softRoute((_) => page));
  }

  void _resetFilters() => setState(() {
    sort = _Sort.relevance;
    minM = null;
    maxM = null;
  });

  Future<void> _openFilters() async {
    final pal = context.colors;
    var s = sort;
    final minC = TextEditingController(text: _fmt(minM));
    final maxC = TextEditingController(text: _fmt(maxM));

    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: pal.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, setSheet) => Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              20,
              24,
              24 + MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'فیلتر نتایج',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: pal.ink,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => setSheet(() {
                        s = _Sort.relevance;
                        minC.clear();
                        maxC.clear();
                      }),
                      child: Text(
                        'پاک کردن',
                        style: TextStyle(color: pal.loss),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'مرتب‌سازی',
                  style: TextStyle(fontSize: 13, color: pal.muted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final e in const [
                      (_Sort.relevance, 'مرتبط‌ترین'),
                      (_Sort.cheapest, 'ارزان‌ترین'),
                      (_Sort.priciest, 'گران‌ترین'),
                    ])
                      ChoiceChip(
                        label: Text(e.$2),
                        selected: s == e.$1,
                        onSelected: (_) => setSheet(() => s = e.$1),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'محدوده قیمت (میلیون تومان)',
                  style: TextStyle(fontSize: 13, color: pal.muted),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _numField(pal, minC, 'از')),
                    const SizedBox(width: 12),
                    Expanded(child: _numField(pal, maxC, 'تا')),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: pal.brand,
                      foregroundColor: pal.onBrand,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'اعمال فیلتر',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (applied == true && mounted) {
      var lo = _parse(minC.text);
      var hi = _parse(maxC.text);
      if (lo != null && hi != null && lo > hi) (lo, hi) = (hi, lo);
      setState(() {
        sort = s;
        minM = lo;
        maxM = hi;
      });
    }
    minC.dispose();
    maxC.dispose();
  }

  static String _fmt(double? v) => v == null
      ? ''
      : (v == v.roundToDouble() ? v.toInt().toString() : v.toString());

  static double? _parse(String t) {
    final n = normalizeFa(t).replaceAll('٫', '.').replaceAll(',', '.');
    return n.isEmpty ? null : double.tryParse(n);
  }

  Widget _numField(AppPalette pal, TextEditingController c, String label) {
    return TextField(
      controller: c,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textDirection: TextDirection.ltr,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹.٫]')),
        LengthLimitingTextInputFormatter(9),
      ],
      style: TextStyle(color: pal.ink, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: pal.soft,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final items = results;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'جستجو',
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: SearchPill(
              hint: 'نام محصول را جستجو کن...',
              filter: true,
              autofocus: !widget.openFilters,
              controller: controller,
              onChanged: (_) => setState(() {}),
              onFilterTap: _openFilters,
              activeFilters: activeFilters,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _chips.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(_chips[i]),
                selected: chip == i,
                showCheckmark: false,
                onSelected: (_) => setState(() => chip = i),
              ),
            ),
          ),
          if (controller.text.trim().isEmpty)
            ValueListenableBuilder<List<String>>(
              valueListenable: recentSearches,
              builder: (context, recent, _) {
                if (recent.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'جستجوهای اخیر',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: pal.muted,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: clearRecents,
                            child: Text(
                              'پاک‌کردن',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: pal.loss,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final q in recent)
                            ActionChip(
                              avatar: Icon(
                                Icons.history_rounded,
                                size: 16,
                                color: pal.muted,
                              ),
                              label: Text(q),
                              onPressed: () => setState(() {
                                controller.text = q;
                                controller.selection = TextSelection.collapsed(
                                  offset: q.length,
                                );
                              }),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
            child: Row(
              children: [
                Text(
                  '${faDigits('${items.length}')} نتیجه',
                  style: TextStyle(fontSize: 12, color: pal.muted),
                ),
                const Spacer(),
                if (activeFilters > 0)
                  GestureDetector(
                    onTap: _resetFilters,
                    child: Text(
                      'حذف فیلترها',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: pal.loss,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      'موردی پیدا نشد',
                      style: TextStyle(fontSize: 14, color: pal.muted),
                    ),
                  )
                : ListView.separated(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) =>
                        _ResultTile(item: items[i], onTap: _openItem),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  final _Item item;
  final ValueChanged<_Item> onTap;

  const _ResultTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final fallback = Container(
      decoration: BoxDecoration(
        color: pal.soft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(item.icon, size: 30, color: pal.brand),
    );

    return Container(
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: pal.shadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => onTap(item),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: item.image == null
                      ? fallback
                      : ProductImage(
                          path: item.image!,
                          background: pal.card,
                          cacheWidth: 192,
                          fallback: fallback,
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: pal.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: pal.muted),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${formatPrice(item.price)} $moneyUnit',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: pal.ink,
                                ),
                              ),
                            ),
                          ),
                          if (item.priceNote.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Text(
                              item.priceNote,
                              style: TextStyle(fontSize: 10.5, color: pal.muted),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: pal.soft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _sectionNames[item.section]!,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: pal.brand,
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
