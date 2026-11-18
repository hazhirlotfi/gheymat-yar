import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config.dart';

const _cacheKey = 'rates_cache';

class LiveRate {
  final int price;
  final double? change;

  const LiveRate(this.price, this.change);
}

class LiveSnapshot {
  final Map<String, LiveRate> rates;
  final DateTime updatedAt;
  final bool stale;

  /// True when this came from the copy saved on the phone, not the server.
  final bool cached;

  const LiveSnapshot(this.rates, this.updatedAt, this.stale, {this.cached = false});
}

LiveSnapshot _parse(String body, {required bool cached}) {
  final json = jsonDecode(body) as Map<String, dynamic>;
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
    cached: cached,
  );
}

/// The last rates received from the server, saved on the phone.
/// Returns null when nothing was saved yet.
Future<LiveSnapshot?> loadCachedRates() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final body = prefs.getString(_cacheKey);
    if (body == null) return null;
    return _parse(body, cached: true);
  } catch (_) {
    return null;
  }
}

/// Fetches fresh rates and saves them. If the server cannot be reached the
/// saved copy is returned instead (marked cached); only when there is no
/// saved copy either does this throw.
Future<LiveSnapshot> fetchRates() async {
  try {
    final res = await http
        .get(Uri.parse(ratesUrl))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    final body = utf8.decode(res.bodyBytes);
    final snapshot = _parse(body, cached: false);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, body);
    } catch (_) {
      // not being able to save is not an error for the user
    }
    return snapshot;
  } catch (_) {
    final saved = await loadCachedRates();
    if (saved != null) return saved;
    rethrow;
  }
}
