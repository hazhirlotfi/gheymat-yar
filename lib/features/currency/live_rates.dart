import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config.dart';

class LiveRate {
  final int price;
  final double? change;

  const LiveRate(this.price, this.change);
}

class LiveSnapshot {
  final Map<String, LiveRate> rates;
  final DateTime updatedAt;
  final bool stale;

  const LiveSnapshot(this.rates, this.updatedAt, this.stale);
}

Future<LiveSnapshot> fetchRates() async {
  final res = await http
      .get(Uri.parse(ratesUrl))
      .timeout(const Duration(seconds: 10));
  if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
  final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  final rates = <String, LiveRate>{};
  (json['rates'] as Map<String, dynamic>).forEach((code, v) {
    rates[code] = LiveRate(
      (v['price'] as num).toInt(),
      (v['change'] as num?)?.toDouble(),
    );
  });
  return LiveSnapshot(
    rates,
    DateTime.parse(json['updated_at'] as String).toLocal(),
    json['stale'] == true,
  );
}
