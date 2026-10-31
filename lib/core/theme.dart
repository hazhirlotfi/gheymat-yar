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

  List<BoxShadow> get shadow => [
    BoxShadow(color: shadowColor, blurRadius: 20, offset: const Offset(0, 8)),
  ];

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

const burgundyNight = AppPalette(
  name: 'شب شرابی',
  description: 'تیره، شرابی روی شب',
  brightness: Brightness.dark,
  bg: Color(0xFF151515),
  card: Color(0xFF1F1F1F),
  border: Color(0xFF2E2E2E),
  brand: Color(0xFF93032E),
  onBrand: Color(0xFFFFFFFF),
  primary: Color(0xFFF06A8D),
  soft: Color(0xFF3B0A19),
  accent: Color(0xFF8A3A52),
  ink: Color(0xFFF4F1F2),
  muted: Color(0xFFA8A3A5),
  profit: Color(0xFF4CC38A),
  loss: Color(0xFFFF6B6B),
  shadowColor: Color(0x66000000),
);

const ghostIndigo = AppPalette(
  name: 'نیلی مه‌آلود',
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
  name: 'کاج شیری',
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
  name: 'سبز جنگلی',
  description: 'روشن، سبز جنگلی (پیش‌فرض)',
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

const palettes = [burgundyNight, ghostIndigo, pineMilk, forestGreen];
const defaultThemeIndex = 3;

final themeIndex = ValueNotifier<int>(defaultThemeIndex);

Future<void> loadTheme() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final i = prefs.getInt('theme');
    if (i != null && i >= 0 && i < palettes.length) themeIndex.value = i;
  } catch (_) {}
}

Future<void> setTheme(int i) async {
  themeIndex.value = i;
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme', i);
  } catch (_) {}
}
