import 'package:flutter/material.dart';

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
