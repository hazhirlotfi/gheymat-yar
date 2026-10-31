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

String formatPrice(int n) => faDigits(
  n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '٬'),
);

String formatShort(int n) {
  if (n >= 1000000000) {
    final v = (n / 1000000000).toStringAsFixed(2);
    final trimmed = v.replaceFirst(RegExp(r'\.?0+$'), '');
    return '${faDigits(trimmed).replaceAll('.', '٫')} میلیارد';
  }
  return '${faDigits('${(n / 1000000).round()}')} میلیون';
}
