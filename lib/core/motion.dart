import 'package:flutter/material.dart';

import 'settings.dart';

/// Short, cheap durations used across the app.
const kFast = Duration(milliseconds: 200);
const kPage = Duration(milliseconds: 240);

/// Light page transition: a quick fade plus a tiny upward slide.
/// Only opacity and a translation are animated, so it stays smooth on
/// low-end phones (no scaling, no blur, no shader work).
Route<T> softRoute<T>(WidgetBuilder builder) {
  final still = reduceMotion.value;
  return PageRouteBuilder<T>(
    transitionDuration: still ? Duration.zero : kPage,
    reverseTransitionDuration: still ? Duration.zero : kFast,
    pageBuilder: (context, _, _) => builder(context),
    transitionsBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Fades and lifts its child into place once, optionally after [delay].
/// Use it with a growing delay (index * 40ms) for a gentle stagger.
class Reveal extends StatefulWidget {
  final Widget child;
  final Duration delay;

  const Reveal({super.key, required this.child, this.delay = Duration.zero});

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutCubic,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.12),
    end: Offset.zero,
  ).animate(_curve);

  @override
  void initState() {
    super.initState();
    if (reduceMotion.value) {
      _c.value = 1;
    } else if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
