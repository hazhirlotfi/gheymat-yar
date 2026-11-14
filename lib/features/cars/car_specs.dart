import 'cars.dart';

/// Sample specs shown on the car details page. These are placeholder
/// figures for the mock-up: edit them here when you have real data.
class CarSpec {
  final int seats;
  final int topSpeed; // km/h
  final int power; // hp
  final String engine;
  final String body;
  final String about;

  const CarSpec({
    required this.seats,
    required this.topSpeed,
    required this.power,
    required this.engine,
    required this.body,
    required this.about,
  });
}

const _fallback = CarSpec(
  seats: 5,
  topSpeed: 165,
  power: 100,
  engine: '۱٫۵ لیتر، ۴ سیلندر',
  body: 'سواری',
  about:
      'خودرویی اقتصادی و پرمصرف‌نشدنی برای رفت‌وآمد روزانه شهری، با '
      'نگهداری آسان و قطعات در دسترس در سراسر کشور.',
);

/// Matched by a word in the car's name; the first match wins.
const _specs = <String, CarSpec>{
  'تارا': CarSpec(
    seats: 5,
    topSpeed: 190,
    power: 150,
    engine: '۱٫۶ لیتر، توربو',
    body: 'سدان',
    about:
        'سدانی مدرن با طراحی امروزی و فضای داخلی راحت. مناسب سفر خانوادگی '
        'و استفاده روزمره، با تجهیزات ایمنی و رفاهی کامل‌تر نسبت به هم‌رده‌ها.',
  ),
  'دنا': CarSpec(
    seats: 5,
    topSpeed: 190,
    power: 113,
    engine: '۱٫۷ لیتر، ۴ سیلندر',
    body: 'سدان',
    about:
        'سدان محبوب ایرانی با کابین جادار و رانندگی پایدار در جاده. گزینه‌ای '
        'متعادل برای کسانی که هم راحتی می‌خواهند و هم قدرت کافی.',
  ),
  'سورن': CarSpec(
    seats: 5,
    topSpeed: 185,
    power: 113,
    engine: '۱٫۷ لیتر، ۴ سیلندر',
    body: 'سدان',
    about:
        'سدان خانوادگی با صندوق عقب بزرگ و تعلیق مناسب جاده‌های ایران؛ '
        'انتخابی جاافتاده برای سفر و رفت‌وآمد.',
  ),
  'پژو': CarSpec(
    seats: 5,
    topSpeed: 175,
    power: 109,
    engine: '۱٫۶ لیتر، ۴ سیلندر',
    body: 'هاچبک',
    about:
        'هاچبک جمع‌وجور و چابک برای ترافیک شهری، با قطعات فراوان و شبکه '
        'خدمات گسترده.',
  ),
  'شاهین': CarSpec(
    seats: 5,
    topSpeed: 180,
    power: 115,
    engine: '۱٫۶ لیتر، ۴ سیلندر',
    body: 'کوپه‌سدان',
    about:
        'خودرویی با ظاهر اسپرت و فضای داخلی امروزی؛ ترکیبی از شکل جذاب و '
        'مصرف منطقی برای استفاده روزانه.',
  ),
  'اطلس': CarSpec(
    seats: 5,
    topSpeed: 170,
    power: 105,
    engine: '۱٫۵ لیتر، ۴ سیلندر',
    body: 'هاچبک',
    about:
        'هاچبک شهری با فضای کابین مناسب و قیمت مقرون‌به‌صرفه، مناسب کسانی '
        'که اولین خودروی خود را می‌خرند.',
  ),
  'ساینا': CarSpec(
    seats: 5,
    topSpeed: 160,
    power: 95,
    engine: '۱٫۵ لیتر، ۴ سیلندر',
    body: 'سدان',
    about:
        'سدان اقتصادی با مصرف سوخت پایین و هزینه نگهداری کم، مناسب '
        'رفت‌وآمد روزانه.',
  ),
  'سهند': CarSpec(
    seats: 5,
    topSpeed: 160,
    power: 95,
    engine: '۱٫۵ لیتر، ۴ سیلندر',
    body: 'سدان',
    about:
        'سدان ساده و مطمئن با سرویس آسان؛ انتخاب رایج برای استفاده شهری و '
        'تاکسی‌های اینترنتی.',
  ),
  'کوییک': CarSpec(
    seats: 5,
    topSpeed: 160,
    power: 95,
    engine: '۱٫۵ لیتر، ۴ سیلندر',
    body: 'هاچبک',
    about:
        'هاچبک کوچک و راحت‌پارک، مناسب خیابان‌های شلوغ شهر با مصرف '
        'سوخت پایین.',
  ),
  'سایپا ۱۵۱': CarSpec(
    seats: 5,
    topSpeed: 150,
    power: 80,
    engine: '۱٫۴ لیتر، ۴ سیلندر',
    body: 'سدان',
    about:
        'سدان اقتصادی و کم‌هزینه با قطعات فراوان و تعمیرات ساده در '
        'هر شهر.',
  ),
};

CarSpec specFor(Car car) {
  for (final e in _specs.entries) {
    if (car.name.contains(e.key)) return e.value;
  }
  return _fallback;
}

String gearboxOf(Car car) {
  if (car.name.contains('اتوماتیک')) return 'اتوماتیک';
  return 'دنده‌ای';
}

String fuelOf(Car car) {
  if (car.name.contains('دوگانه')) return 'دوگانه‌سوز';
  if (car.name.contains('توربو')) return 'بنزین (توربو)';
  return 'بنزین';
}
