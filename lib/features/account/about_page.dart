import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/config.dart';
import '../../core/product.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Scaffold(
      backgroundColor: pal.bg,
      appBar: AppBar(
        title: Text(
          'درباره قیمت‌یار',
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
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: const [
            _BrandHeader(),
            SizedBox(height: 32),
            _Section(
              icon: Icons.info_rounded,
              title: 'درباره ما',
              body:
                  'قیمت‌یار یک محصول دیجیتال مستقل با هدف ساده‌تر کردن فرایند '
                  'جست‌وجو، بررسی و مقایسه قیمت محصولات است.\n\n'
                  'ما تلاش می‌کنیم دسترسی به اطلاعات را ساده‌تر کنیم تا '
                  'تصمیم‌گیری برای خرید، آگاهانه‌تر باشد.',
            ),
            _Rule(),
            _Section(
              icon: Icons.flag_rounded,
              title: 'ماموریت ما',
              headline: 'خرید بهتر، با اطلاعات بهتر.',
              body:
                  'ایجاد تجربه‌ای ساده و کاربردی برای بررسی محصولات و مقایسه '
                  'قیمت‌ها، بدون پیچیدگی‌های غیرضروری.',
            ),
            _Rule(),
            _Section(
              icon: Icons.visibility_rounded,
              title: 'شفافیت اطلاعات',
              body:
                  'قیمت‌ها ممکن است بر اساس منبع و زمان به‌روزرسانی تغییر '
                  'کنند. پیش از خرید، اطلاعات نهایی را از فروشنده بررسی کنید.',
            ),
            _Rule(),
            _ContactSection(),
            SizedBox(height: 36),
            _Footer(),
          ],
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: pal.soft,
            border: Border.all(color: pal.border),
            boxShadow: pal.shadow,
          ),
          child: const LogoMark(size: 40),
        ),
        const SizedBox(height: 16),
        Text(
          'قیمت‌یار',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: pal.primary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'انتخاب آگاهانه، خرید هوشمندانه',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: pal.muted),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: pal.soft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            'نسخه ${faDigits(appVersion).replaceAll('.', '٫')}',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: pal.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: pal.soft,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 18, color: pal.primary),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: pal.ink,
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? headline;
  final String body;

  const _Section({
    required this.icon,
    required this.title,
    required this.body,
    this.headline,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(icon: icon, title: title),
        const SizedBox(height: 14),
        if (headline != null) ...[
          Text(
            headline!,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: pal.primary,
            ),
          ),
          const SizedBox(height: 8),
        ],
        Text(
          body,
          style: TextStyle(fontSize: 13, height: 1.9, color: pal.muted),
        ),
      ],
    );
  }
}

class _ContactSection extends StatelessWidget {
  const _ContactSection();

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(const ClipboardData(text: supportEmail));
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(const SnackBar(content: Text('ایمیل کپی شد')));
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(icon: Icons.email_rounded, title: 'ارتباط با ما'),
        const SizedBox(height: 14),
        Text(
          'پیشنهادها، انتقادها و گزارش مشکلات',
          style: TextStyle(fontSize: 13, height: 1.9, color: pal.muted),
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: pal.card,
            borderRadius: BorderRadius.circular(24),
            boxShadow: pal.shadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _copy(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            supportEmail,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: pal.ink,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.copy_rounded, size: 20, color: pal.primary),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Column(
      children: [
        Text(
          '© ${faDigits('2026')} قیمت‌یار',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: pal.ink,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'ساخته‌شده با دقت، برای انتخابی بهتر.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: pal.muted),
        ),
      ],
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Divider(height: 1, thickness: 1, color: context.colors.border),
    );
  }
}
