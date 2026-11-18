import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/motion.dart';
import '../../core/product.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../categories/categories_page.dart';
import '../currency/favorites.dart';
import 'account_pages.dart';

/// تنظیمات: display, prices, feel and data, in iOS-style grouped cards.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _scaleLabels = ['کوچک', 'معمولی', 'بزرگ'];
  static const _refreshLabels = ['خاموش', '۳۰ ثانیه', '۱ دقیقه', '۵ دقیقه'];

  Future<bool> _confirm(
    BuildContext context,
    String title,
    String body,
    String action,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('انصراف'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  void _toast(BuildContext context, String message) {
    final m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;

    return Scaffold(
      backgroundColor: pal.bg,
      appBar: AppBar(
        title: Text(
          'تنظیمات',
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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          _Group(
            title: 'نمایش',
            index: 0,
            children: [
              _NavRow(
                icon: Icons.palette_rounded,
                colors: categoryDecks[4],
                title: 'ظاهر برنامه',
                trailing: ValueListenableBuilder<ThemeMode>(
                  valueListenable: themeMode,
                  builder: (context, mode, _) => Text(
                    themeModeLabel(mode),
                    style: TextStyle(fontSize: 13, color: pal.muted),
                  ),
                ),
                onTap: () =>
                    Navigator.push(context, softRoute((_) => const ThemePage())),
              ),
              ValueListenableBuilder<double>(
                valueListenable: textScale,
                builder: (context, scale, _) => _ChoiceRow(
                  icon: Icons.text_fields_rounded,
                  colors: categoryDecks[1],
                  title: 'اندازه متن',
                  subtitle: 'روی همه صفحه‌های برنامه اعمال می‌شود.',
                  labels: _scaleLabels,
                  index: textScaleOptions.indexOf(scale).clamp(0, 2).toInt(),
                  onChanged: (i) => setTextScale(textScaleOptions[i]),
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: reduceMotion,
                builder: (context, on, _) => _SwitchRow(
                  icon: Icons.animation_rounded,
                  colors: categoryDecks[5],
                  title: 'کاهش انیمیشن',
                  subtitle: 'انتقال‌ها و ورود کارت‌ها ساده می‌شود.',
                  value: on,
                  onChanged: setReduceMotion,
                ),
              ),
            ],
          ),
          _Group(
            title: 'قیمت‌ها',
            index: 1,
            children: [
              ValueListenableBuilder<int>(
                valueListenable: refreshSeconds,
                builder: (context, s, _) => _ChoiceRow(
                  icon: Icons.sync_rounded,
                  colors: categoryDecks[0],
                  title: 'به‌روزرسانی خودکار',
                  subtitle: 'برای صفحه ارز، طلا و رمزارز. با کشیدن صفحه به پایین هم می‌توانی دستی به‌روز کنی.',
                  labels: _refreshLabels,
                  index: refreshOptions.indexOf(s).clamp(0, 3).toInt(),
                  onChanged: (i) => setRefreshSeconds(refreshOptions[i]),
                ),
              ),
              ValueListenableBuilder<bool>(
                valueListenable: useRial,
                builder: (context, on, _) => _SwitchRow(
                  icon: Icons.payments_rounded,
                  colors: categoryDecks[3],
                  title: 'نمایش قیمت به ریال',
                  subtitle: 'قیمت‌ها ده برابر و با واحد ریال نشان داده می‌شوند.',
                  value: on,
                  onChanged: setUseRial,
                ),
              ),
            ],
          ),
          _Group(
            title: 'حس برنامه',
            index: 2,
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: hapticsOn,
                builder: (context, on, _) => _SwitchRow(
                  icon: Icons.vibration_rounded,
                  colors: categoryDecks[6],
                  title: 'لرزش لمسی',
                  subtitle: 'یک لرزش سبک هنگام انتخاب تب و ستاره‌دار کردن.',
                  value: on,
                  onChanged: (v) {
                    setHaptics(v);
                    if (v) haptic();
                  },
                ),
              ),
            ],
          ),
          _Group(
            title: 'داده‌ها',
            index: 3,
            children: [
              ValueListenableBuilder<Set<String>>(
                valueListenable: favorites,
                builder: (context, set, _) => _NavRow(
                  icon: Icons.star_rounded,
                  colors: categoryDecks[7],
                  title: 'پاک‌کردن علاقه‌مندی‌ها',
                  trailing: Text(
                    '${faDigits('${set.length}')} مورد',
                    style: TextStyle(fontSize: 13, color: pal.muted),
                  ),
                  onTap: () async {
                    if (set.isEmpty) {
                      _toast(context, 'علاقه‌مندی‌ای ذخیره نشده');
                      return;
                    }
                    final ok = await _confirm(
                      context,
                      'پاک‌کردن علاقه‌مندی‌ها',
                      'همه ارزها و سکه‌هایی که ستاره‌دار کرده‌ای از لیست حذف می‌شوند.',
                      'پاک کن',
                    );
                    if (ok) await clearFavorites();
                  },
                ),
              ),
              _NavRow(
                icon: Icons.restart_alt_rounded,
                colors: const (Color(0xFF475569), Color(0xFF64748B)),
                title: 'بازنشانی تنظیمات',
                onTap: () async {
                  final ok = await _confirm(
                    context,
                    'بازنشانی تنظیمات',
                    'اندازه متن، انیمیشن، به‌روزرسانی، واحد قیمت و لرزش به حالت اولیه برمی‌گردند. ظاهر برنامه تغییر نمی‌کند.',
                    'بازنشانی',
                  );
                  if (ok) {
                    await resetSettings();
                    if (context.mounted) _toast(context, 'تنظیمات بازنشانی شد');
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              'قیمت‌یار نسخه ${faDigits(appVersion).replaceAll('.', '٫')}',
              style: TextStyle(fontSize: 12, color: pal.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final String title;
  final int index;
  final List<Widget> children;

  const _Group({
    required this.title,
    required this.index,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Reveal(
        delay: Duration(milliseconds: 60 * index),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 14, bottom: 8),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: pal.muted,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: pal.card,
                borderRadius: BorderRadius.circular(22),
                boxShadow: pal.shadow,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Material(
                  color: Colors.transparent,
                  child: Column(
                    children: [
                      for (var i = 0; i < children.length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            thickness: 1,
                            indent: 64,
                            color: pal.border,
                          ),
                        children[i],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  final IconData icon;
  final (Color, Color) colors;

  const _IconTile({required this.icon, required this.colors});

  @override
  Widget build(BuildContext context) {
    final (from, to) = colors;
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [from, to],
        ),
        boxShadow: [
          BoxShadow(
            color: to.withValues(alpha: 0.30),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, size: 19, color: Colors.white),
    );
  }
}

class _NavRow extends StatelessWidget {
  final IconData icon;
  final (Color, Color) colors;
  final String title;
  final Widget? trailing;
  final VoidCallback onTap;

  const _NavRow({
    required this.icon,
    required this.colors,
    required this.title,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            _IconTile(icon: icon, colors: colors),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: pal.ink,
                ),
              ),
            ),
            if (trailing != null) ...[trailing!, const SizedBox(width: 6)],
            Icon(Icons.chevron_left_rounded, size: 22, color: pal.muted),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final (Color, Color) colors;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.icon,
    required this.colors,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        child: Row(
          children: [
            _IconTile(icon: icon, colors: colors),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: pal.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11.5, height: 1.5, color: pal.muted),
                  ),
                ],
              ),
            ),
            Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeTrackColor: pal.brand,
              activeThumbColor: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  final IconData icon;
  final (Color, Color) colors;
  final String title;
  final String subtitle;
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  const _ChoiceRow({
    required this.icon,
    required this.colors,
    required this.title,
    required this.subtitle,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconTile(icon: icon, colors: colors),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: pal.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(fontSize: 11.5, height: 1.5, color: pal.muted),
          ),
          const SizedBox(height: 10),
          SegmentedTabs(labels: labels, index: index, onChanged: onChanged),
        ],
      ),
    );
  }
}
