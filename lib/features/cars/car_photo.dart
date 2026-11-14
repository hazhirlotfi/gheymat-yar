import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'cars.dart';

/// The car's photo, cropped to fill its box. Cars without a photo yet get a
/// theme-coloured placeholder with a car icon.
class CarPhoto extends StatelessWidget {
  final Car car;
  final int cacheWidth;

  const CarPhoto({super.key, required this.car, this.cacheWidth = 480});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Image.asset(
      'assets/images/cars/${car.image}',
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      errorBuilder: (context, error, stack) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [pal.brand, Color.lerp(pal.brand, pal.accent, 0.5)!],
          ),
        ),
        child: Center(
          child: Icon(
            Icons.directions_car_rounded,
            size: 56,
            color: Colors.white.withValues(alpha: 0.85),
          ),
        ),
      ),
    );
  }
}
