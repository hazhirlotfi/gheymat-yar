import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPalette extends ThemeExtension<AppPalette> {
  final String name;
  final String description;
  final Brightness brightness;
  final Color bg;
  final Color card;
  final Color border;
  final Color brand;
  final Color onBrand;
  final Color primary;
  final Color soft;
  final Color accent;
  final Color ink;
  final Color muted;
  final Color profit;
  final Color loss;
  final Color shadowColor;

  const AppPalette({
    required this.name,
    required this.description,
    required this.brightness,
    required this.bg,
    required this.card,
    required this.border,
    required this.brand,
    required this.onBrand,
    required this.primary,
    required this.soft,
    required this.accent,
    required this.ink,
    required this.muted,
    required this.profit,
    required this.loss,
    required this.shadowColor,
  });

  /// Layered shadow that gives cards a little physical weight:
  /// a tight contact shadow, a mid shadow and a wide soft ambient one.
  List<BoxShadow> get shadow => [
    BoxShadow(
      color: _scaled(shadowColor, 2.4),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: _scaled(shadowColor, 1.6),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: shadowColor,
      blurRadius: 24,
      spreadRadius: -4,
      offset: const Offset(0, 12),
    ),
  ];

  static Color _scaled(Color c, double k) =>
      c.withValues(alpha: (c.a * k).clamp(0.0, 1.0).toDouble());

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    final first = t < 0.5;
    return AppPalette(
      name: first ? name : other.name,
      description: first ? description : other.description,
      brightness: first ? brightness : other.brightness,
      bg: l(bg, other.bg),
      card: l(card, other.card),
      border: l(border, other.border),
      brand: l(brand, other.brand),
      onBrand: l(onBrand, other.onBrand),
      primary: l(primary, other.primary),
      soft: l(soft, other.soft),
      accent: l(accent, other.accent),
      ink: l(ink, other.ink),
      muted: l(muted, other.muted),
      profit: l(profit, other.profit),
      loss: l(loss, other.loss),
      shadowColor: l(shadowColor, other.shadowColor),
    );
  }
}

extension PaletteContext on BuildContext {
  AppPalette get colors => Theme.of(this).extension<AppPalette>()!;
}

/// Light: white background. One blue accent, everything else neutral.
const lightPalette = AppPalette(
  name: 'روشن',
  description: 'پس‌زمینه سفید با تأکید آبی',
  brightness: Brightness.light,
  bg: Color(0xFFFFFFFF),
  card: Color(0xFFF4F5F7),
  border: Color(0xFFE5E7EB),
  brand: Color(0xFF1F6BFF),
  onBrand: Color(0xFFFFFFFF),
  primary: Color(0xFF0A0A0B),
  soft: Color(0xFFE8F0FF),
  accent: Color(0xFF0B3BB8),
  ink: Color(0xFF0A0A0B),
  muted: Color(0xFF6B7280),
  profit: Color(0xFF16A34A),
  loss: Color(0xFFEF4444),
  shadowColor: Color(0x140A0A0B),
);

/// Dark: true black background. Same blue accent as light mode.
const darkPalette = AppPalette(
  name: 'تاریک',
  description: 'پس‌زمینه مشکی با تأکید آبی',
  brightness: Brightness.dark,
  bg: Color(0xFF000000),
  card: Color(0xFF141416),
  border: Color(0xFF26262A),
  brand: Color(0xFF1F6BFF),
  onBrand: Color(0xFFFFFFFF),
  primary: Color(0xFFF5F5F7),
  soft: Color(0xFF0F1D3A),
  accent: Color(0xFF0B3BB8),
  ink: Color(0xFFF5F5F7),
  muted: Color(0xFF9CA3AF),
  profit: Color(0xFF16A34A),
  loss: Color(0xFFEF4444),
  shadowColor: Color(0x00000000),
);

/// Which mode the app uses: follow the phone, or always light / dark.
final themeMode = ValueNotifier<ThemeMode>(ThemeMode.system);

String themeModeLabel(ThemeMode m) => switch (m) {
  ThemeMode.light => 'روشن',
  ThemeMode.dark => 'تاریک',
  ThemeMode.system => 'خودکار',
};

Future<void> loadTheme() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final v = prefs.getString('theme_mode');
    for (final m in ThemeMode.values) {
      if (m.name == v) themeMode.value = m;
    }
  } catch (_) {}
}

Future<void> setThemeMode(ThemeMode m) async {
  themeMode.value = m;
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', m.name);
  } catch (_) {}
}

ThemeData _build(AppPalette p) => ThemeData(
  fontFamily: 'Vazirmatn',
  brightness: p.brightness,
  scaffoldBackgroundColor: p.bg,
  colorScheme: ColorScheme.fromSeed(
    seedColor: p.brand,
    brightness: p.brightness,
  ).copyWith(
    primary: p.brand,
    onPrimary: p.onBrand,
    surface: p.bg,
    onSurface: p.ink,
    surfaceContainerHigh: p.card,
  ),
  extensions: [p],
);

/// Built once (ColorScheme.fromSeed is not free).
final ThemeData lightTheme = _build(lightPalette);
final ThemeData darkTheme = _build(darkPalette);
