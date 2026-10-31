import 'package:flutter/material.dart';

import 'product.dart';
import 'theme.dart';
import 'widgets.dart';

class ProductListPage extends StatefulWidget {
  final String title;
  final String subtitle;
  final String imageDir;
  final List<Product> products;

  const ProductListPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imageDir,
    required this.products,
  });

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final q = query.trim().toLowerCase();
    final items = widget.products
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.variant.toLowerCase().contains(q),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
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
      body: ListView.builder(
        padding: EdgeInsets.all(24),
        itemCount: items.isEmpty ? 2 : items.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.subtitle,
                    style: TextStyle(fontSize: 12, color: pal.muted),
                  ),
                  SizedBox(height: 14),
                  SearchPill(
                    hint: 'جستجو در ${widget.title}...',
                    onChanged: (v) => setState(() => query = v),
                  ),
                ],
              ),
            );
          }
          if (items.isEmpty) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'موردی پیدا نشد',
                  style: TextStyle(fontSize: 14, color: pal.muted),
                ),
              ),
            );
          }
          return Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: _ProductCard(product: items[i - 1], imageDir: widget.imageDir),
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final String imageDir;

  const _ProductCard({required this.product, required this.imageDir});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: pal.shadow,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: Image.asset(
              'assets/images/$imageDir/${product.image}',
              fit: BoxFit.contain,
              cacheWidth: 216,
              errorBuilder: (context, error, stack) =>
                  Icon(Icons.image_rounded, size: 40, color: pal.border),
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: pal.ink,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  product.variant,
                  style: TextStyle(fontSize: 12, color: pal.muted),
                ),
                SizedBox(height: 8),
                Text(
                  '${formatPrice(product.price)} تومان',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: pal.ink,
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
