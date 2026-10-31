import 'package:flutter/material.dart';

import '../../core/theme.dart';

class AccountView extends StatelessWidget {
  const AccountView({super.key});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          Text(
            'حساب کاربری',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: pal.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'برنامه را به سلیقه خودت شخصی‌سازی کن.',
            style: TextStyle(fontSize: 13, color: pal.muted),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(24),
              boxShadow: pal.shadow,
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: pal.soft,
                  ),
                  child: Icon(Icons.person_rounded, size: 30, color: pal.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'کاربر مهمان',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: pal.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ورود و ثبت‌نام به‌زودی',
                        style: TextStyle(fontSize: 12, color: pal.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Icon(Icons.palette_rounded, color: pal.primary, size: 24),
              const SizedBox(width: 6),
              Text(
                'پوسته برنامه',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: pal.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'رنگ‌بندی دلخواهت را انتخاب کن؛ انتخاب تو ذخیره می‌شود.',
            style: TextStyle(fontSize: 12, color: pal.muted),
          ),
          const SizedBox(height: 14),
          ValueListenableBuilder<int>(
            valueListenable: themeIndex,
            builder: (context, selected, _) => Column(
              children: [
                for (var i = 0; i < palettes.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ThemeCard(
                      palette: palettes[i],
                      selected: i == selected,
                      onTap: () => setTheme(i),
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

class _ThemeCard extends StatelessWidget {
  final AppPalette palette;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeCard({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: selected ? pal.primary : pal.border,
          width: selected ? 1.5 : 1,
        ),
        boxShadow: pal.shadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                _Preview(palette: palette),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        palette.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: pal.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        palette.description,
                        style: TextStyle(fontSize: 12, color: pal.muted),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? pal.primary : pal.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  final AppPalette palette;

  const _Preview({required this.palette});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.brand,
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            width: 40,
            height: 10,
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: palette.border),
            ),
          ),
        ],
      ),
    );
  }
}
