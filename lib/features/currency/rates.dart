import 'package:flutter/material.dart';

class Rate {
  final String name;
  final String code;
  final String kind;
  final int price;
  final double? change;
  final IconData? icon;
  final String label;
  final Color? fg;

  const Rate(
    this.name,
    this.code,
    this.kind,
    this.price, {
    this.change,
    this.icon,
    String? label,
    this.fg,
  }) : label = label ?? code;
}

const _usd = Rate(
  'دلار آمریکا',
  'USD',
  'ارز رسمی',
  271060,
  change: 0.21,
  icon: Icons.attach_money_rounded,
);
const _eur = Rate(
  'یورو',
  'EUR',
  'ارز رسمی',
  301900,
  change: 0.14,
  icon: Icons.euro_rounded,
  fg: Color(0xFF2F63E0),
);
const _gbp = Rate(
  'پوند انگلیس',
  'GBP',
  'ارز رسمی',
  361690,
  icon: Icons.currency_pound_rounded,
);
const _aed = Rate('درهم امارات', 'AED', 'ارز رسمی', 74289, change: -0.10);
const _try = Rate(
  'لیر ترکیه',
  'TRY',
  'ارز رسمی',
  5460,
  icon: Icons.currency_lira_rounded,
);
const _cny = Rate(
  'یوان چین',
  'CNY',
  'ارز رسمی',
  40770,
  icon: Icons.currency_yuan_rounded,
);
const _cad = Rate('دلار کانادا', 'CAD', 'ارز رسمی', 193960);
const _chf = Rate(
  'فرانک سوئیس',
  'CHF',
  'ارز رسمی',
  327820,
  icon: Icons.currency_franc_rounded,
);
const _sar = Rate('ریال عربستان', 'SAR', 'ارز رسمی', 72387);
const _kwd = Rate('دینار کویت', 'KWD', 'ارز رسمی', 873070);

const _usdt = Rate(
  'تتر',
  'USDT',
  'استیبل‌کوین',
  272498,
  change: 0.46,
  label: 'T',
  fg: Color(0xFF26A17B),
);
const _btc = Rate(
  'بیت‌کوین',
  'BTC',
  'رمزارز',
  21120082500,
  change: -3.19,
  icon: Icons.currency_bitcoin_rounded,
  fg: Color(0xFFF7931A),
);
const _eth = Rate(
  'اتریوم',
  'ETH',
  'رمزارز',
  609519830,
  change: -3.08,
  fg: Color(0xFF627EEA),
);
const _bnb = Rate(
  'بایننس‌کوین',
  'BNB',
  'رمزارز',
  190997980,
  fg: Color(0xFFC99A0E),
);
const _xrp = Rate(
  'ریپل',
  'XRP',
  'رمزارز',
  340630,
  fg: Color(0xFF23292F),
);

const featuredRates = [_eur, _btc, _usd, _usdt];

const fiatRates = [_usd, _eur, _gbp, _aed, _try, _cny, _cad, _chf, _sar, _kwd];

const cryptoRates = [_usdt, _btc, _eth, _bnb, _xrp];
