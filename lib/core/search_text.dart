/// Normalizes Persian/Arabic text so that searching is forgiving:
/// Arabic ي/ك become ی/ک, Persian/Arabic digits become Latin digits,
/// diacritics and ZWNJ/tatweel are dropped, and case is ignored.
String normalizeFa(String input) {
  const fa = '۰۱۲۳۴۵۶۷۸۹';
  const ar = '٠١٢٣٤٥٦٧٨٩';
  final b = StringBuffer();
  for (final r in input.runes) {
    final ch = String.fromCharCode(r);
    switch (ch) {
      case 'ي':
      case 'ى':
        b.write('ی');
      case 'ك':
        b.write('ک');
      case 'ۀ':
      case 'ة':
        b.write('ه');
      case 'أ':
      case 'إ':
        b.write('ا');
      case '‌': // ZWNJ
      case '‍':
      case 'ـ': // tatweel
        b.write(' ');
      default:
        final code = r;
        if (code >= 0x064B && code <= 0x065F) break; // harakat
        final i = fa.indexOf(ch) >= 0 ? fa.indexOf(ch) : ar.indexOf(ch);
        b.write(i >= 0 ? '$i' : ch.toLowerCase());
    }
  }
  return b.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// True when every word of [query] appears somewhere in [haystack]
/// (both normalized). An empty query matches everything.
bool matchesQuery(String haystack, String query) {
  final q = normalizeFa(query);
  if (q.isEmpty) return true;
  final h = normalizeFa(haystack);
  return q.split(' ').every(h.contains);
}
