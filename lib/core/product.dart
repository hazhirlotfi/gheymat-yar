class Product {
  final String name;
  final String variant;
  final int price;
  final String image;

  const Product(this.name, this.variant, this.price, this.image);
}

String formatPrice(int n) {
  const digits = '۰۱۲۳۴۵۶۷۸۹';
  final grouped = n.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '٬',
  );
  return grouped
      .split('')
      .map((c) => digits.contains(c) || c == '٬' ? c : digits[int.parse(c)])
      .join();
}
