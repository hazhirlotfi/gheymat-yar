class Car {
  final String name;
  final String brand;
  final int market;
  final int factory;
  final double? change;
  final String image;

  const Car(
    this.name,
    this.brand,
    this.market,
    this.factory,
    this.image, {
    this.change,
  });

  /// Id used in favourites (kept apart from the rate ids).
  String get id => 'car:$name';
}

Car? carById(String id) {
  for (final c in cars) {
    if (c.id == id) return c;
  }
  return null;
}

const ikco = 'ایران‌خودرو';
const saipa = 'سایپا';

const cars = [
  Car('تارا اتوماتیک (توربو)', ikco, 4210000000, 2740000000, 'tara.jpg'),
  Car(
    'دنا پلاس اتوماتیک',
    ikco,
    4155000000,
    2611000000,
    'dena.jpg',
    change: 0,
  ),
  Car(
    'شاهین اتوماتیک G',
    saipa,
    3330000000,
    1560776000,
    'shahin.jpg',
    change: 0,
  ),
  Car(
    'پژو ۲۰۷ پانوراما (دنده‌ای)',
    ikco,
    3240000000,
    1967000000,
    'peugeot_207.jpg',
  ),
  Car('دنا پلاس (MT6)', ikco, 3130000000, 2172700000, 'dena.jpg'),
  Car('تارا (دستی V1)', ikco, 3100000000, 2063700000, 'tara.jpg'),
  Car('سورن (TU5P)', ikco, 3020000000, 1931370000, 'soren.jpg'),
  Car(
    'سورن پلاس دوگانه‌سوز (کپسول کوچک)',
    ikco,
    2900000000,
    1924100000,
    'soren.jpg',
  ),
  Car('شاهین GL', saipa, 2830000000, 1418020000, 'shahin.jpg', change: 0),
  Car('پژو ۲۰۷ (موتور TU3)', ikco, 2520000000, 1740000000, 'peugeot_207.jpg'),
  Car('اطلس G', saipa, 2055000000, 1136671000, 'atlas.jpg'),
  Car('ساینا دوگانه‌سوز', saipa, 1985000000, 1072100000, 'saina.jpg'),
  Car('سهند S', saipa, 1870000000, 1031400000, 'sahand.jpg'),
  Car('اطلس S', saipa, 1840000000, 1021736000, 'atlas.jpg'),
  Car('ساینا S', saipa, 1752000000, 992900000, 'saina.jpg'),
  Car('کوییک GX', saipa, 1730000000, 1063750000, 'quick.jpg', change: 0),
  Car('کوییک S', saipa, 1720000000, 1032500000, 'quick.jpg'),
  Car('سایپا ۱۵۱ GX', saipa, 1560000000, 1189631000, 'saipa_151.jpg', change: 0),
];
