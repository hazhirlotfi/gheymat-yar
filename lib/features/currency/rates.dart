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
  final Color? fg;
  final String? liveKey;

  const Rate(
    this.name,
    this.code,
    this.kind,
    this.price, {
    this.change,
    this.icon,
    String? label,
    this.fg,
    this.liveKey,
  }) : label = label ?? code;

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
      fg: fg,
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
  fg: Color(0xFF2F63E0),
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

const _goldColor = Color(0xFFC99A0E);

const _gold18 = Rate(
  'طلای ۱۸ عیار',
  'طلا',
  'هر گرم',
  26143870,
  change: 0,
  icon: Icons.toll_rounded,
  fg: _goldColor,
  liveKey: 'GOLD18',
);
const _mesghal = Rate(
  'مثقال طلا',
  'طلا',
  'هر مثقال',
  113250000,
  icon: Icons.toll_rounded,
  fg: _goldColor,
  liveKey: 'MESGHAL',
);
const _emami = Rate(
  'سکه امامی',
  'سکه',
  'تمام‌سکه',
  266500000,
  change: 0,
  icon: Icons.monetization_on_rounded,
  fg: _goldColor,
  liveKey: 'EMAMI',
);
const _bahar = Rate(
  'سکه بهار آزادی',
  'سکه',
  'تمام‌سکه',
  258000000,
  icon: Icons.monetization_on_rounded,
  fg: _goldColor,
  liveKey: 'BAHAR',
);
const _nim = Rate(
  'نیم‌سکه',
  'سکه',
  'هر عدد',
  141000000,
  icon: Icons.monetization_on_rounded,
  fg: _goldColor,
  liveKey: 'NIM',
);
const _rob = Rate(
  'ربع‌سکه',
  'سکه',
  'هر عدد',
  76500000,
  icon: Icons.monetization_on_rounded,
  fg: _goldColor,
  liveKey: 'ROB',
);

const featuredRates = [_eur, _btc, _usd, _usdt, _gold18, _emami];

const fiatRates = [_usd, _eur, _gbp, _aed, _try, _cny, _cad, _chf, _sar, _kwd];

const cryptoRates = [_usdt, _btc, _eth, _bnb, _xrp];

const goldRates = [_gold18, _mesghal, _emami, _bahar, _nim, _rob];
