import 'package:flutter/material.dart';

import 'product.dart';
import 'settings.dart';
import 'theme.dart';

/// Plain page background (white in light mode, black in dark mode).
class Backdrop extends StatelessWidget {
  final Widget child;

  const Backdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(color: context.colors.bg, child: child);
  }
}

class LogoMark extends StatelessWidget {
  final double size;

  const LogoMark({super.key, this.size = 34});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return SizedBox(
      width: size + 6,
      height: size + 6,
      child: Stack(
        children: [
          Positioned(
            left: 6,
            top: 6,
            child: Icon(
              Icons.sell_rounded,
              size: size,
              color: pal.accent.withValues(alpha: 0.35),
            ),
          ),
          Icon(Icons.sell_rounded, size: size, color: pal.brand),
        ],
      ),
    );
  }
}

class SearchPill extends StatelessWidget {
  final String hint;
  final bool filter;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final bool autofocus;

  /// When set, the pill acts as a button (no keyboard) that calls this.
  final VoidCallback? onTap;

  /// Called when the tune button is pressed (only shown when [filter]).
  final VoidCallback? onFilterTap;

  /// Number of active filters; shows a badge on the tune button.
  final int activeFilters;

  const SearchPill({
    super.key,
    required this.hint,
    this.filter = false,
    this.onChanged,
    this.controller,
    this.autofocus = false,
    this.onTap,
    this.onFilterTap,
    this.activeFilters = 0,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      height: 60,
      padding: EdgeInsetsDirectional.only(start: 18, end: filter ? 8 : 18),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(30),
        boxShadow: pal.shadow,
      ),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: pal.primary, size: 26),
          SizedBox(width: 10),
          Expanded(
            child: onTap != null
                ? GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onTap,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        hint,
                        style: TextStyle(color: pal.muted, fontSize: 14),
                      ),
                    ),
                  )
                : TextField(
                    controller: controller,
                    autofocus: autofocus,
                    onChanged: onChanged,
                    textInputAction: TextInputAction.search,
                    style: TextStyle(fontSize: 14, color: pal.ink),
                    cursorColor: pal.primary,
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: TextStyle(color: pal.muted, fontSize: 14),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
          ),
          if (filter)
            GestureDetector(
              onTap: onFilterTap ?? onTap,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: pal.brand,
                    ),
                    child: Icon(Icons.tune_rounded, color: pal.onBrand, size: 22),
                  ),
                  if (activeFilters > 0)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 18,
                        height: 18,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: pal.loss,
                          border: Border.all(color: pal.card, width: 2),
                        ),
                        child: Text(
                          faDigits('$activeFilters'),
                          style: const TextStyle(
                            fontSize: 9,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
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

class ChangeChip extends StatelessWidget {
  final double? change;

  const ChangeChip(this.change, {super.key});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final c = change;
    final color = c == null || c == 0 ? pal.muted : (c > 0 ? pal.profit : pal.loss);
    final icon = c == null || c == 0
        ? null
        : (c > 0 ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded);
    final text = c == null
        ? '—'
        : c == 0
        ? 'بدون تغییر'
        : '${faDigits(c.abs().toStringAsFixed(2)).replaceAll('.', '٫')}٪';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Icon(icon, size: 18, color: color),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class SegmentedTabs extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      padding: EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: pal.shadow,
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Material(
                color: i == index ? pal.soft : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    haptic();
                    onChanged(i);
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                        color: i == index ? pal.brand : pal.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The default user avatar (the glowing orb), cropped to a circle.
/// Falls back to a plain person icon if the image can't be loaded.
class UserAvatar extends StatelessWidget {
  final double size;

  const UserAvatar({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: Image.asset(
          'assets/images/avatar.jpg',
          fit: BoxFit.cover,
          cacheWidth: (size * 3).round(),
          errorBuilder: (context, error, stack) => ColoredBox(
            color: pal.primary,
            child: Icon(Icons.person_rounded, size: size * 0.55, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

/// Product photo that is shot on a white background.
///
/// Light mode: the photo is multiplied with the surface behind it, so the
/// white vanishes into the card instead of showing as a white box.
/// Dark mode: a white rounded tile keeps the photo looking intentional.
class ProductImage extends StatelessWidget {
  final String path;

  /// The colour of the surface the photo sits on (card, soft tile...).
  final Color background;
  final int cacheWidth;
  final Widget fallback;
  final double radius;

  const ProductImage({
    super.key,
    required this.path,
    required this.background,
    required this.cacheWidth,
    required this.fallback,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    if (pal.brightness == Brightness.dark) {
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Image.asset(
          path,
          fit: BoxFit.contain,
          cacheWidth: cacheWidth,
          errorBuilder: (_, _, _) => fallback,
        ),
      );
    }
    return Image.asset(
      path,
      fit: BoxFit.contain,
      cacheWidth: cacheWidth,
      color: background,
      colorBlendMode: BlendMode.multiply,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

/// A row of small pills for choosing how a list is sorted.
class SortPills extends StatelessWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  const SortPills({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (var i = 0; i < labels.length; i++)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: GestureDetector(
                onTap: () {
                  haptic();
                  onChanged(i);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? pal.brand : pal.card,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: i == index ? pal.onBrand : pal.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Briefly tints its child green or red when [value] goes up or down.
class FlashOnChange extends StatefulWidget {
  final num value;
  final Widget child;

  const FlashOnChange({super.key, required this.value, required this.child});

  @override
  State<FlashOnChange> createState() => _FlashOnChangeState();
}

class _FlashOnChangeState extends State<FlashOnChange>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  Color _tint = Colors.transparent;

  @override
  void didUpdateWidget(FlashOnChange old) {
    super.didUpdateWidget(old);
    if (widget.value == old.value) return;
    final pal = context.colors;
    _tint = widget.value > old.value ? pal.profit : pal.loss;
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final a = _c.isAnimating ? (1 - _c.value) * 0.22 : 0.0;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: _tint.withValues(alpha: a),
            borderRadius: BorderRadius.circular(8),
          ),
          child: child,
        );
      },
    );
  }
}
