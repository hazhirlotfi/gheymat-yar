import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/settings.dart';

const _key = 'favorite_rates';

/// Ids of the rates the user starred (see `Rate.id`).
final favorites = ValueNotifier<Set<String>>(<String>{});

Future<void> loadFavorites() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    favorites.value = (prefs.getStringList(_key) ?? const <String>[]).toSet();
  } catch (_) {
    // start with no favourites
  }
}

Future<void> toggleFavorite(String id) async {
  haptic();
  final next = {...favorites.value};
  if (!next.remove(id)) next.add(id);
  favorites.value = next;
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, next.toList());
  } catch (_) {
    // the star still works for this session
  }
}

Future<void> clearFavorites() async {
  favorites.value = <String>{};
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  } catch (_) {
    // nothing else to do
  }
}
