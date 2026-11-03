import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import 'profile.dart';

PreferredSizeWidget _appBar(BuildContext context, String title) {
  final pal = context.colors;
  return AppBar(
    title: Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: pal.primary,
      ),
    ),
    backgroundColor: pal.bg,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
  );
}

// ---------------------------------------------------------------------------
// اطلاعات شخصی
// ---------------------------------------------------------------------------

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  late final TextEditingController name;
  late final TextEditingController phone;
  late final TextEditingController email;

  @override
  void initState() {
    super.initState();
    final p = profile.value;
    name = TextEditingController(text: p.name);
    phone = TextEditingController(text: p.phone);
    email = TextEditingController(text: p.email);
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await saveProfile(
      Profile(
        name: name.text.trim(),
        phone: phone.text.trim(),
        email: email.text.trim(),
      ),
    );
    navigator.pop();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(const SnackBar(content: Text('اطلاعات ذخیره شد')));
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;

    return Scaffold(
      appBar: _appBar(context, 'اطلاعات شخصی'),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'این اطلاعات فقط روی همین دستگاه ذخیره می‌شود.',
            style: TextStyle(fontSize: 12, color: pal.muted),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(24),
              boxShadow: pal.shadow,
            ),
            child: Column(
              children: [
                _FieldRow(
                  icon: Icons.person_rounded,
                  label: 'نام',
                  controller: name,
                  formatters: [LengthLimitingTextInputFormatter(40)],
                ),
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: pal.border,
                ),
                _FieldRow(
                  icon: Icons.phone_rounded,
                  label: 'شماره موبایل',
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  ltr: true,
                  formatters: [LengthLimitingTextInputFormatter(15)],
                ),
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: pal.border,
                ),
                _FieldRow(
                  icon: Icons.email_rounded,
                  label: 'ایمیل',
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  ltr: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: pal.brand,
                foregroundColor: pal.onBrand,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              child: const Text(
                'ذخیره',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool ltr;
  final List<TextInputFormatter>? formatters;

  const _FieldRow({
    required this.icon,
    required this.label,
    required this.controller,
    this.keyboardType,
    this.ltr = false,
    this.formatters,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: pal.soft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: pal.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11, color: pal.muted)),
                const SizedBox(height: 2),
                TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  inputFormatters: formatters,
                  textDirection: ltr ? TextDirection.ltr : null,
                  textAlign: ltr ? TextAlign.right : TextAlign.start,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: pal.ink,
                  ),
                  cursorColor: pal.primary,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 4),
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

// ---------------------------------------------------------------------------
// ثبت‌نام
// ---------------------------------------------------------------------------

String _latinDigits(String s) {
  const fa = '۰۱۲۳۴۵۶۷۸۹';
  const ar = '٠١٢٣٤٥٦٧٨٩';
  final b = StringBuffer();
  for (final c in s.runes) {
    final ch = String.fromCharCode(c);
    final i = fa.indexOf(ch) >= 0 ? fa.indexOf(ch) : ar.indexOf(ch);
    b.write(i >= 0 ? '$i' : ch);
  }
  return b.toString();
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  String? error;

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final n = name.text.trim();
    final ph = _latinDigits(phone.text.trim());
    final em = email.text.trim();

    String? err;
    if (n.length < 2) {
      err = 'نام خود را وارد کن';
    } else if (!RegExp(r'^09\d{9}$').hasMatch(ph)) {
      err = 'شماره موبایل معتبر نیست (مثال: 09123456789)';
    } else if (em.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(em)) {
      err = 'ایمیل معتبر نیست';
    }
    if (err != null) {
      setState(() => error = err);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await saveProfile(Profile(name: n, phone: ph, email: em));
    navigator.pop();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(content: Text('ثبت‌نام با موفقیت انجام شد')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    Widget divider() => Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: pal.border,
    );

    return Scaffold(
      appBar: _appBar(context, 'ثبت‌نام'),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'برای ساخت حساب کاربری، اطلاعات زیر را وارد کن. '
            'فعلاً اطلاعات فقط روی همین دستگاه ذخیره می‌شود.',
            style: TextStyle(fontSize: 12, color: pal.muted, height: 1.7),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: pal.card,
              borderRadius: BorderRadius.circular(24),
              boxShadow: pal.shadow,
            ),
            child: Column(
              children: [
                _FieldRow(
                  icon: Icons.person_rounded,
                  label: 'نام و نام خانوادگی',
                  controller: name,
                  formatters: [LengthLimitingTextInputFormatter(40)],
                ),
                divider(),
                _FieldRow(
                  icon: Icons.phone_rounded,
                  label: 'شماره موبایل',
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  ltr: true,
                  formatters: [LengthLimitingTextInputFormatter(11)],
                ),
                divider(),
                _FieldRow(
                  icon: Icons.email_rounded,
                  label: 'ایمیل (اختیاری)',
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  ltr: true,
                ),
              ],
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            Text(error!, style: TextStyle(fontSize: 12, color: pal.loss)),
          ],
          const SizedBox(height: 20),
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: pal.brand,
                foregroundColor: pal.onBrand,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              child: const Text(
                'ثبت‌نام',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ظاهر برنامه
// ---------------------------------------------------------------------------

class ThemePage extends StatelessWidget {
  const ThemePage({super.key});

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;

    return Scaffold(
      appBar: _appBar(context, 'ظاهر برنامه'),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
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
