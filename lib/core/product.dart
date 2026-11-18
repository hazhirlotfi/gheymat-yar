import 'settings.dart';

class Product {
  final String name;
  final String variant;
  final int price;
  final String image;

  const Product(this.name, this.variant, this.price, this.image);
}

String faDigits(String s) {
  const digits = '۰۱۲۳۴۵۶۷۸۹';
  return s.replaceAllMapped(RegExp(r'\d'), (m) => digits[int.parse(m[0]!)]);
}

/// Prices are stored in toman. The unit shown follows the settings.
String get moneyUnit => useRial.value ? 'ریال' : 'تومان';

String formatPrice(int toman) {
  final n = useRial.value ? toman * 10 : toman;
  return faDigits(
    n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '٬'),
  );
}

String formatShort(int toman) {
  final n = useRial.value ? toman * 10 : toman;
  if (n >= 1000000000) {
    final v = (n / 1000000000).toStringAsFixed(2);
    final trimmed = v.replaceFirst(RegExp(r'\.?0+$'), '');
    return '${faDigits(trimmed).replaceAll('.', '٫')} میلیارد';
  }
  return '${faDigits('${(n / 1000000).round()}')} میلیون';
}

/// Id of a phone or laptop in the favourites (kind = its image folder).
String productId(String kind, Product p) => 'p:$kind:${p.name}|${p.variant}';
