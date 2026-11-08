import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/motion.dart';
import '../../core/product.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import 'about_page.dart';
import 'account_pages.dart';
import 'profile.dart';

class _MenuItem {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
  });
}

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
      _toast(context, 'هنوز وارد حساب کاربری نشده‌ای');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('خروج از حساب کاربری'),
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

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          const _BrandRow(),
          const SizedBox(height: 28),
          const _ProfileHeader(),
          const SizedBox(height: 20),
          ValueListenableBuilder<Profile>(
            valueListenable: profile,
            builder: (context, p, _) => p.isRegistered
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: SizedBox(
                      height: 54,
                      child: FilledButton.icon(
                        onPressed: () =>
                            _open(context, (_) => const RegisterPage()),
                        icon: const Icon(Icons.person_add_rounded),
                        label: const Text(
                          'ثبت‌نام / ساخت حساب کاربری',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: pal.brand,
                          foregroundColor: pal.onBrand,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
          _MenuGroup(
            items: [
              _MenuItem(
                icon: Icons.person_rounded,
                title: 'اطلاعات شخصی',
                onTap: () => _open(context, (_) => const PersonalInfoPage()),
              ),
              _MenuItem(
                icon: Icons.workspace_premium_rounded,
                title: 'اشتراک من',
                onTap: soon,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _MenuGroup(
            items: [
              _MenuItem(
                icon: Icons.notifications_rounded,
                title: 'مدیریت اعلان‌ها',
                onTap: soon,
              ),
              _MenuItem(
                icon: Icons.palette_rounded,
                title: 'ظاهر برنامه',
                trailing: ValueListenableBuilder<int>(
                  valueListenable: themeIndex,
                  builder: (context, i, _) => Text(
                    palettes[i].name,
                    style: TextStyle(fontSize: 12, color: pal.muted),
                  ),
                ),
                onTap: () => _open(context, (_) => const ThemePage()),
              ),
              _MenuItem(
                icon: Icons.settings_rounded,
                title: 'تنظیمات عمومی',
                onTap: soon,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _MenuGroup(
            items: [
              _MenuItem(
                icon: Icons.info_rounded,
                title: 'درباره قیمت‌یار',
                onTap: () => _open(context, (_) => const AboutPage()),
              ),
              _MenuItem(
                icon: Icons.verified_user_rounded,
                title: 'حریم خصوصی',
                onTap: soon,
              ),
              _MenuItem(
                icon: Icons.description_rounded,
                title: 'قوانین و مقررات',
                onTap: soon,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _LogoutCard(onTap: () => _logout(context)),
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

class _BrandRow extends StatelessWidget {
  const _BrandRow();

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'قیمت‌یار',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: pal.primary,
          ),
        ),
        const SizedBox(width: 8),
        const LogoMark(size: 28),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Column(
      children: [
        Container(
          width: 104,
          height: 104,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: pal.soft,
            border: Border.all(color: pal.border),
            boxShadow: pal.shadow,
          ),
          child: Icon(Icons.person_rounded, size: 60, color: pal.primary),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<Profile>(
          valueListenable: profile,
          builder: (context, p, _) {
            final name = p.name.trim();
            return Text(
              name.isEmpty ? 'کاربر قیمت‌یار' : name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: pal.ink,
              ),
            );
          },
        ),
        const SizedBox(height: 4),
        Text('خوش آمدید!', style: TextStyle(fontSize: 13, color: pal.muted)),
      ],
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
        borderRadius: BorderRadius.circular(24),
        boxShadow: pal.shadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 16,
                    endIndent: 16,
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
    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: pal.soft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(item.icon, size: 22, color: pal.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                item.title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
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
        color: Color.alphaBlend(pal.loss.withValues(alpha: 0.08), pal.card),
        borderRadius: BorderRadius.circular(24),
        boxShadow: pal.shadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout_rounded, size: 22, color: pal.loss),
                  const SizedBox(width: 10),
                  Text(
                    'خروج از حساب کاربری',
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
