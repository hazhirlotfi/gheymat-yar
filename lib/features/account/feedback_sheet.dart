import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/config.dart';
import '../../core/product.dart';
import '../../core/theme.dart';

/// Lets the user write a note or bug report and copy it (with the app
/// version) to send by email. There is no server to post it to yet.
Future<void> showFeedbackSheet(BuildContext context) {
  final pal = context.colors;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: pal.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _FeedbackSheet(),
  );
}

class _FeedbackSheet extends StatefulWidget {
  const _FeedbackSheet();

  @override
  State<_FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<_FeedbackSheet> {
  final text = TextEditingController();

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  Future<void> _copyMessage() async {
    final note = text.text.trim();
    if (note.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    await Clipboard.setData(
      ClipboardData(text: '$note\n\nقیمت‌یار نسخه $appVersion'),
    );
    nav.pop();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(content: Text('پیام کپی شد؛ آن را برای ایمیل پشتیبانی بفرست')),
    );
  }

  Future<void> _copyEmail() async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(const ClipboardData(text: supportEmail));
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(const SnackBar(content: Text('ایمیل کپی شد')));
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.colors;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ارسال بازخورد',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: pal.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'نظر، پیشنهاد یا خطایی که دیدی را بنویس. پیام را کپی می‌کنیم و نسخهٔ برنامه ${faDigits(appVersion).replaceAll('.', '٫')} هم به آن اضافه می‌شود.',
            style: TextStyle(fontSize: 12, height: 1.7, color: pal.muted),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: text,
            onChanged: (_) => setState(() {}),
            minLines: 4,
            maxLines: 6,
            style: TextStyle(fontSize: 14, color: pal.ink),
            decoration: InputDecoration(
              hintText: 'پیام تو...',
              filled: true,
              fillColor: pal.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: text.text.trim().isEmpty ? null : _copyMessage,
              style: FilledButton.styleFrom(
                backgroundColor: pal.brand,
                foregroundColor: pal.onBrand,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text(
                'کپی پیام',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _copyEmail,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.email_rounded, size: 18, color: pal.brand),
                  const SizedBox(width: 8),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      supportEmail,
                      style: TextStyle(fontSize: 13, color: pal.ink),
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.copy_rounded, size: 18, color: pal.muted),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
