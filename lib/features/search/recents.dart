import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'recent_searches';
const _max = 8;

/// The last things the user searched for, newest first.
final recentSearches = ValueNotifier<List<String>>(const []);

Future<void> loadRecents() async {
  try {
    final p = await SharedPreferences.getInstance();
    recentSearches.value = p.getStringList(_key) ?? const [];
  } catch (_) {
    // start empty
  }
}

Future<void> addRecent(String query) async {
  final q = query.trim();
  if (q.length < 2) return;
  final next = [q, ...recentSearches.value.where((e) => e != q)];
  recentSearches.value = next.take(_max).toList();
  try {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_key, recentSearches.value);
  } catch (_) {
    // still shown for this session
  }
}

Future<void> clearRecents() async {
  recentSearches.value = const [];
  try {
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
  } catch (_) {
    // nothing else to do
  }
}
