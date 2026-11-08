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

const ghostIndigo = AppPalette(
  name: 'B',
  description: 'روشن، نیلی روی سفید مه‌آلود',
  brightness: Brightness.light,
  bg: Color(0xFFF7F7FF),
  card: Color(0xFFFFFFFF),
  border: Color(0xFFE3E3F2),
  brand: Color(0xFF27187E),
  onBrand: Color(0xFFFFFFFF),
  primary: Color(0xFF27187E),
  soft: Color(0xFFE9E7FA),
  accent: Color(0xFF7A6FC4),
  ink: Color(0xFF17133A),
  muted: Color(0xFF6B6A8A),
  profit: Color(0xFF207443),
  loss: Color(0xFFB7473D),
  shadowColor: Color(0x1427187E),
);

const pineMilk = AppPalette(
  name: 'C',
  description: 'روشن، سبز کاجی روی شیری',
  brightness: Brightness.light,
  bg: Color(0xFFFDFFF5),
  card: Color(0xFFFFFFFF),
  border: Color(0xFFE7EBD8),
  brand: Color(0xFF00311F),
  onBrand: Color(0xFFFDFFF5),
  primary: Color(0xFF00311F),
  soft: Color(0xFFEEF3DF),
  accent: Color(0xFF4E8068),
  ink: Color(0xFF0B2A1D),
  muted: Color(0xFF66786B),
  profit: Color(0xFF1B8A4F),
  loss: Color(0xFFB7473D),
  shadowColor: Color(0x1400311F),
);

const forestGreen = AppPalette(
  name: 'A',
  description: 'روشن، سبز جنگلی',
  brightness: Brightness.light,
  bg: Color(0xFFFAFBFC),
  card: Color(0xFFFFFFFF),
  border: Color(0xFFE9ECEA),
  brand: Color(0xFF174B35),
  onBrand: Color(0xFFFFFFFF),
  primary: Color(0xFF174B35),
  soft: Color(0xFFEAF3ED),
  accent: Color(0xFF75A987),
  ink: Color(0xFF202923),
  muted: Color(0xFF737B75),
  profit: Color(0xFF207443),
  loss: Color(0xFFB7473D),
  shadowColor: Color(0x14174B35),
);

const officialNavy = AppPalette(
  name: 'D',
  description: 'روشن، سرمه‌ای رسمی با خاکستری سرد (پیش‌فرض)',
  brightness: Brightness.light,
  bg: Color(0xFFF3F5F9),
  card: Color(0xFFFFFFFF),
  border: Color(0xFFDCE2EC),
  brand: Color(0xFF0F2A4A),
  onBrand: Color(0xFFFFFFFF),
  primary: Color(0xFF14365F),
  soft: Color(0xFFE2E9F4),
  accent: Color(0xFF3F6CA8),
  ink: Color(0xFF0B1A30),
  muted: Color(0xFF5E6B7F),
  profit: Color(0xFF1E7B4D),
  loss: Color(0xFFB3392F),
  shadowColor: Color(0x1F14365F),
);

const palettes = [forestGreen, ghostIndigo, pineMilk, officialNavy];
const defaultThemeIndex = 3;

final themeIndex = ValueNotifier<int>(defaultThemeIndex);

Future<void> loadTheme() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final i = prefs.getInt('theme_v3');
    if (i != null && i >= 0 && i < palettes.length) themeIndex.value = i;
  } catch (_) {}
}

Future<void> setTheme(int i) async {
  themeIndex.value = i;
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_v3', i);
  } catch (_) {}
}

/// One [ThemeData] per palette, built once (ColorScheme.fromSeed is not free).
final List<ThemeData> themes = [
  for (final p in palettes)
    ThemeData(
      fontFamily: 'Vazirmatn',
      brightness: p.brightness,
      scaffoldBackgroundColor: p.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.brand,
        brightness: p.brightness,
      ),
      extensions: [p],
    ),
];
