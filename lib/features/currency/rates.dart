import 'package:flutter/material.dart';

import 'live_rates.dart';

class Rate {
  final String name;
  final String code;
  final String kind;
  final int price;
  final double? change;
  final IconData? icon;
  final String label;
  final String? liveKey;

  const Rate(
    this.name,
    this.code,
    this.kind,
    this.price, {
    this.change,
    this.icon,
    String? label,
    this.liveKey,
  }) : label = label ?? code;

  /// Stable id used for favourites and lookups.
  String get id => liveKey ?? code;

  bool get isCrypto => kind == 'رمزارز' || kind == 'استیبل‌کوین';
  bool get isCoin => kind == 'تمام‌سکه' || kind == 'هر عدد';
  bool get isGoldBar => kind == 'هر گرم' || kind == 'هر مثقال';

  /// What one unit of this rate is called in the converter.
  String get unit => switch (kind) {
    'هر گرم' => 'گرم',
    'هر مثقال' => 'مثقال',
    'تمام‌سکه' || 'هر عدد' => 'عدد',
    _ => code,
  };

  Rate applyLive(Map<String, LiveRate>? live) {
    final l = liveKey == null ? null : live?[liveKey];
    if (l == null) return this;
    return Rate(
      name,
      code,
      kind,
      l.price,
      change: l.change,
      icon: icon,
      label: label,
      liveKey: liveKey,
    );
  }
}

const _usd = Rate(
  'دلار آمریکا',
  'USD',
  'ارز رسمی',
  271060,
  change: 0.21,
  icon: Icons.attach_money_rounded,
  liveKey: 'USD',
);
const _eur = Rate(
  'یورو',
  'EUR',
  'ارز رسمی',
  301900,
  change: 0.14,
  icon: Icons.euro_rounded,
  liveKey: 'EUR',
);
const _gbp = Rate(
  'پوند انگلیس',
  'GBP',
  'ارز رسمی',
  361690,
  icon: Icons.currency_pound_rounded,
  liveKey: 'GBP',
);
const _aed = Rate(
  'درهم امارات',
  'AED',
  'ارز رسمی',
  74289,
  change: -0.10,
  liveKey: 'AED',
);
const _try = Rate(
  'لیر ترکیه',
  'TRY',
  'ارز رسمی',
  5460,
  icon: Icons.currency_lira_rounded,
  liveKey: 'TRY',
);
const _cny = Rate(
  'یوان چین',
  'CNY',
  'ارز رسمی',
  40770,
  icon: Icons.currency_yuan_rounded,
  liveKey: 'CNY',
);
const _cad = Rate(
  'دلار کانادا',
  'CAD',
  'ارز رسمی',
  193960,
  liveKey: 'CAD',
);
const _chf = Rate(
  'فرانک سوئیس',
  'CHF',
  'ارز رسمی',
  327820,
  icon: Icons.currency_franc_rounded,
  liveKey: 'CHF',
);
const _sar = Rate(
  'ریال عربستان',
  'SAR',
  'ارز رسمی',
  72387,
  liveKey: 'SAR',
);
const _kwd = Rate(
  'دینار کویت',
  'KWD',
  'ارز رسمی',
  873070,
  liveKey: 'KWD',
);

const _usdt = Rate(
  'تتر',
  'USDT',
  'استیبل‌کوین',
  272498,
  change: 0.46,
  label: 'T',
);
const _btc = Rate(
  'بیت‌کوین',
  'BTC',
  'رمزارز',
  21120082500,
  change: -3.19,
  icon: Icons.currency_bitcoin_rounded,
);
const _eth = Rate(
  'اتریوم',
  'ETH',
  'رمزارز',
  609519830,
  change: -3.08,
);
const _bnb = Rate(
  'بایننس‌کوین',
  'BNB',
  'رمزارز',
  190997980,
);
const _xrp = Rate(
  'ریپل',
  'XRP',
  'رمزارز',
  340630,
);

const _gold18 = Rate(
  'طلای ۱۸ عیار',
  'طلا',
  'هر گرم',
  26143870,
  change: 0,
  icon: Icons.toll_rounded,
  liveKey: 'GOLD18',
);
const _mesghal = Rate(
  'مثقال طلا',
  'طلا',
  'هر مثقال',
  113250000,
  icon: Icons.toll_rounded,
  liveKey: 'MESGHAL',
);
const _emami = Rate(
  'سکه امامی',
  'سکه',
  'تمام‌سکه',
  266500000,
  change: 0,
  icon: Icons.monetization_on_rounded,
  liveKey: 'EMAMI',
);
const _bahar = Rate(
  'سکه بهار آزادی',
  'سکه',
  'تمام‌سکه',
  258000000,
  icon: Icons.monetization_on_rounded,
  liveKey: 'BAHAR',
);
const _nim = Rate(
  'نیم‌سکه',
  'سکه',
  'هر عدد',
  141000000,
  icon: Icons.monetization_on_rounded,
  liveKey: 'NIM',
);
const _rob = Rate(
  'ربع‌سکه',
  'سکه',
  'هر عدد',
  76500000,
  icon: Icons.monetization_on_rounded,
  liveKey: 'ROB',
);

const featuredRates = [_eur, _btc, _usd, _usdt, _gold18, _emami];

const fiatRates = [_usd, _eur, _gbp, _aed, _try, _cny, _cad, _chf, _sar, _kwd];

const cryptoRates = [_usdt, _btc, _eth, _bnb, _xrp];

const goldRates = [_gold18, _mesghal, _emami, _bahar, _nim, _rob];

const allRates = [...fiatRates, ...cryptoRates, ...goldRates];

Rate? rateById(String id) {
  for (final r in allRates) {
    if (r.id == id) return r;
  }
  return null;
}
