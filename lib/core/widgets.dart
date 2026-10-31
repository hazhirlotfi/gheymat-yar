import 'package:flutter/material.dart';

import 'product.dart';
import 'theme.dart';

class Backdrop extends StatelessWidget {
  final Widget child;

  const Backdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const Positioned(top: -150, left: -130, child: _Blob(340, 0.9)),
        const Positioned(bottom: 80, left: -170, child: _Blob(320, 0.55)),
        child,
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final double alpha;

  const _Blob(this.size, this.alpha);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: paleGreen.withValues(alpha: alpha),
      ),
    );
  }
}

class LogoMark extends StatelessWidget {
  final double size;

  const LogoMark({super.key, this.size = 34});

  @override
  Widget build(BuildContext context) {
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
              color: mutedGreen.withValues(alpha: 0.35),
            ),
          ),
          Icon(Icons.sell_rounded, size: size, color: green),
        ],
      ),
    );
  }
}

class SearchPill extends StatelessWidget {
  final String hint;
  final bool filter;
  final ValueChanged<String>? onChanged;

  const SearchPill({
    super.key,
    required this.hint,
    this.filter = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: EdgeInsetsDirectional.only(start: 18, end: filter ? 8 : 18),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(30),
        boxShadow: softShadow,
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: green, size: 26),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              style: const TextStyle(fontSize: 14, color: ink),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: muted, fontSize: 14),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (filter)
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: green,
              ),
              child: const Icon(Icons.tune_rounded, color: Colors.white, size: 22),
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
    final c = change;
    final color = c == null || c == 0 ? muted : (c > 0 ? profit : loss);
    final icon = c == null || c == 0
        ? null
        : (c > 0 ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded);
    final text = c == null
        ? '—'
        : c == 0
        ? 'بدون تغییر'
        : '${faDigits(c.abs().toStringAsFixed(2)).replaceAll('.', '٫')}٪';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: softShadow,
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Material(
                color: i == index ? paleGreen : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onChanged(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                        color: i == index ? green : muted,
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
