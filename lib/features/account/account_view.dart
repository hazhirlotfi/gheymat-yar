import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/config.dart';
import '../../core/motion.dart';
import '../../core/product.dart';
import '../../core/theme.dart';
import '../categories/categories_page.dart';
import 'about_page.dart';
import 'account_pages.dart';
import 'profile.dart';

/// Neutral grey for settings rows that have no colour of their own.
const _slate = (Color(0xFF475569), Color(0xFF64748B));

class _MenuItem {
  final IconData icon;
  final String title;
  final (Color, Color) colors;
  final Widget? trailing;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.colors,
    required this.onTap,
    this.trailing,
  });
}

/// The "پروفایل" tab: a default cover with a centred avatar on top, then
/// grouped settings rows with coloured icon tiles.
class AccountView extends StatelessWidget {
  const AccountView({super.key});

  void _toast(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _open(BuildContext context, WidgetBuilder page) {
    Navigator.push(context, softRoute(page));
  }

  Future<void> _logout(BuildContext context) async {
    if (!profile.value.isRegistered) {
      _toast(context, 'هنوز پروفایلی نساخته‌ای');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('خروج از پروفایل'),
        content: const Text('اطلاعات ذخیره‌شده روی این دستگاه پاک می‌شود.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('انصراف'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('خروج'),
          ),
        ],
      ),
    );
    if (ok == true) await clearProfile();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    void soon() => _toast(context, 'این بخش به‌زودی اضافه می‌شود');

    final groups = <(String, List<_MenuItem>)>[
      (
        'حساب',
        [
          _MenuItem(
            icon: Icons.person_rounded,
            title: 'اطلاعات شخصی',
            colors: categoryDecks[0],
            onTap: () => _open(context, (_) => const PersonalInfoPage()),
          ),
          _MenuItem(
            icon: Icons.workspace_premium_rounded,
            title: 'اشتراک من',
            colors: categoryDecks[6],
            onTap: soon,
          ),
        ],
      ),
      (
        'برنامه',
        [
          _MenuItem(
            icon: Icons.notifications_rounded,
            title: 'مدیریت اعلان‌ها',
            colors: categoryDecks[1],
            onTap: soon,
          ),
          _MenuItem(
            icon: Icons.palette_rounded,
            title: 'ظاهر برنامه',
            colors: categoryDecks[4],
            trailing: ValueListenableBuilder<int>(
              valueListenable: themeIndex,
              builder: (context, i, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palettes[i].brand,
                      border: Border.all(color: pal.border),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    palettes[i].name,
                    style: TextStyle(fontSize: 13, color: pal.muted),
                  ),
                ],
              ),
            ),
            onTap: () => _open(context, (_) => const ThemePage()),
          ),
          _MenuItem(
            icon: Icons.settings_rounded,
            title: 'تنظیمات عمومی',
            colors: _slate,
            onTap: soon,
          ),
        ],
      ),
      (
        'درباره',
        [
          _MenuItem(
            icon: Icons.info_rounded,
            title: 'درباره قیمت‌یار',
            colors: categoryDecks[5],
            onTap: () => _open(context, (_) => const AboutPage()),
          ),
          _MenuItem(
            icon: Icons.verified_user_rounded,
            title: 'حریم خصوصی',
            colors: categoryDecks[2],
            onTap: soon,
          ),
          _MenuItem(
            icon: Icons.description_rounded,
            title: 'قوانین و مقررات',
            colors: categoryDecks[7],
            onTap: soon,
          ),
        ],
      ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          const _Cover(),
          const SizedBox(height: 64),
          _Identity(
            onEdit: () => _open(context, (_) => const PersonalInfoPage()),
            onRegister: () => _open(context, (_) => const RegisterPage()),
          ),
          const SizedBox(height: 26),
          for (final (i, g) in groups.indexed)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Reveal(
                delay: Duration(milliseconds: 80 + i * 60),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 14,
                        bottom: 8,
                      ),
                      child: Text(
                        g.$1,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: pal.muted,
                        ),
                      ),
                    ),
                    _MenuGroup(items: g.$2),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _LogoutCard(onTap: () => _logout(context)),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'نسخه ${faDigits(appVersion).replaceAll('.', '٫')}',
              style: TextStyle(fontSize: 12, color: pal.muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Default cover: a theme-coloured gradient with soft shapes, and the
/// avatar sitting centred on its bottom edge.
class _Cover extends StatelessWidget {
  const _Cover();

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final top = MediaQuery.paddingOf(context).top;
    final end = Color.lerp(pal.brand, pal.accent, 0.5)!;
    const radius = BorderRadius.vertical(bottom: Radius.circular(36));

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: pal.brand.withValues(alpha: 0.30),
                blurRadius: 24,
                spreadRadius: -8,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: SizedBox(
              height: 142 + top,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [pal.brand, end],
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: -60,
                    top: -90,
                    child: Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.22),
                            Colors.white.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    end: -40,
                    bottom: -70,
                    child: Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.07),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    end: 34,
                    top: top + 24,
                    child: Transform.rotate(
                      angle: -0.3,
                      child: Icon(
                        Icons.sell_rounded,
                        size: 56,
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 44,
                    bottom: 26,
                    child: Icon(
                      Icons.trending_up_rounded,
                      size: 46,
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.only(top: top + 14),
                      child: Text(
                        'پروفایل',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: pal.onBrand,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Positioned(
          left: 0,
          right: 0,
          bottom: -56,
          child: Center(child: _Avatar()),
        ),
      ],
    );
  }
}

/// Default avatar: gradient disc with a ring that matches the page
/// background, so it looks cut out of the cover. Shows the first letter of
/// the name once a profile exists, a person silhouette before that.
class _Avatar extends StatelessWidget {
  const _Avatar();

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return ValueListenableBuilder<Profile>(
      valueListenable: profile,
      builder: (context, p, _) {
        final name = p.name.trim();
        return Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: pal.bg,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.10),
                blurRadius: 3,
                offset: const Offset(0, 1.5),
              ),
              BoxShadow(
                color: pal.brand.withValues(alpha: 0.28),
                blurRadius: 18,
                spreadRadius: -4,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.all(5),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [pal.accent, pal.primary],
              ),
            ),
            child: name.isEmpty
                ? const Icon(
                    Icons.person_rounded,
                    size: 62,
                    color: Colors.white,
                  )
                : Text(
                    String.fromCharCode(name.runes.first),
                    style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
          ),
        );
      },
    );
  }
}

/// Name, contact line and the main profile action, centred under the avatar.
class _Identity extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onRegister;

  const _Identity({required this.onEdit, required this.onRegister});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return ValueListenableBuilder<Profile>(
      valueListenable: profile,
      builder: (context, p, _) {
        final name = p.name.trim();
        final contact = p.phone.trim().isNotEmpty
            ? faDigits(p.phone.trim())
            : p.email.trim();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Text(
                name.isEmpty ? 'کاربر قیمت‌یار' : name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: pal.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                contact.isEmpty ? 'خوش آمدید!' : contact,
                textDirection: contact.isEmpty
                    ? null
                    : TextDirection.ltr,
                style: TextStyle(fontSize: 13, color: pal.muted),
              ),
              const SizedBox(height: 16),
              if (p.isRegistered)
                _PillButton(
                  icon: Icons.edit_rounded,
                  label: 'ویرایش پروفایل',
                  onTap: onEdit,
                )
              else
                SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: onRegister,
                    icon: const Icon(Icons.person_add_rounded, size: 20),
                    label: const Text(
                      'ثبت‌نام / ساخت پروفایل',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: pal.brand,
                      foregroundColor: pal.onBrand,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _PillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PillButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: pal.border),
        boxShadow: pal.shadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: pal.primary),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: pal.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuGroup extends StatelessWidget {
  final List<_MenuItem> items;

  const _MenuGroup({required this.items});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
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
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 64,
                    color: pal.border,
                  ),
                _MenuRow(item: items[i]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final _MenuItem item;

  const _MenuRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    final (from, to) = item.colors;
    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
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
              child: Icon(item.icon, size: 19, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: pal.ink,
                ),
              ),
            ),
            if (item.trailing != null) ...[
              item.trailing!,
              const SizedBox(width: 6),
            ],
            Icon(Icons.chevron_left_rounded, size: 22, color: pal.muted),
          ],
        ),
      ),
    );
  }
}

class _LogoutCard extends StatelessWidget {
  final VoidCallback onTap;

  const _LogoutCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(22),
        boxShadow: pal.shadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout_rounded, size: 20, color: pal.loss),
                  const SizedBox(width: 10),
                  Text(
                    'خروج از پروفایل',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: pal.loss,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
