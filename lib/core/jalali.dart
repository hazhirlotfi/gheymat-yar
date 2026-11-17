import 'product.dart';

const _months = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

/// Persian week, starting on Saturday.
const _weekdays = [
  'شنبه',
  'یکشنبه',
  'دوشنبه',
  'سه‌شنبه',
  'چهارشنبه',
  'پنجشنبه',
  'جمعه',
];

/// Gregorian to Jalali (the common 33-year cycle algorithm).
({int year, int month, int day}) toJalali(DateTime dt) {
  const offsets = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
  final gy = dt.year, gm = dt.month, gd = dt.day;
  final gy2 = gm > 2 ? gy + 1 : gy;
  var days =
      355666 +
      365 * gy +
      (gy2 + 3) ~/ 4 -
      (gy2 + 99) ~/ 100 +
      (gy2 + 399) ~/ 400 +
      gd +
      offsets[gm - 1];
  var jy = -1595 + 33 * (days ~/ 12053);
  days %= 12053;
  jy += 4 * (days ~/ 1461);
  days %= 1461;
  if (days > 365) {
    jy += (days - 1) ~/ 365;
    days = (days - 1) % 365;
  }
  final int jm, jd;
  if (days < 186) {
    jm = 1 + days ~/ 31;
    jd = 1 + days % 31;
  } else {
    jm = 7 + (days - 186) ~/ 30;
    jd = 1 + (days - 186) % 30;
  }
  return (year: jy, month: jm, day: jd);
}

/// "۲۷ آبان ۱۴۰۵"
String jalaliDate(DateTime dt) {
  final j = toJalali(dt);
  return faDigits('${j.day} ${_months[j.month - 1]} ${j.year}');
}

/// "دوشنبه ۲۷ آبان ۱۴۰۵"
String jalaliDateWithWeekday(DateTime dt) {
  // DateTime.weekday: Monday = 1 ... Sunday = 7. Saturday must be index 0.
  final day = _weekdays[(dt.weekday + 1) % 7];
  return '$day ${jalaliDate(dt)}';
}

/// "۲۷ آبان" (no year), for short labels.
String jalaliShort(DateTime dt) {
  final j = toJalali(dt);
  return faDigits('${j.day} ${_months[j.month - 1]}');
}
