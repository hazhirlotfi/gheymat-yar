import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App settings, saved on the device. Each one is a ValueNotifier so the
/// screens that care about it rebuild the moment it changes.

/// Text size multiplier: 0.9 small, 1.0 normal, 1.15 large.
final textScale = ValueNotifier<double>(1.0);

/// Skips page transitions and card reveal animations.
final reduceMotion = ValueNotifier<bool>(false);

/// Auto refresh for the currency page, in seconds. 0 means off.
final refreshSeconds = ValueNotifier<int>(60);

/// Light vibration on taps.
final hapticsOn = ValueNotifier<bool>(true);

/// Show prices in rial (toman x 10) instead of toman.
final useRial = ValueNotifier<bool>(false);

const textScaleOptions = [0.9, 1.0, 1.15];
const refreshOptions = [0, 30, 60, 300];

const _kScale = 'set_text_scale';
const _kMotion = 'set_reduce_motion';
const _kRefresh = 'set_refresh_seconds';
const _kHaptics = 'set_haptics';
const _kRial = 'set_use_rial';

Future<void> loadSettings() async {
  try {
    final p = await SharedPreferences.getInstance();
    textScale.value = p.getDouble(_kScale) ?? 1.0;
    reduceMotion.value = p.getBool(_kMotion) ?? false;
    refreshSeconds.value = p.getInt(_kRefresh) ?? 60;
    hapticsOn.value = p.getBool(_kHaptics) ?? true;
    useRial.value = p.getBool(_kRial) ?? false;
  } catch (_) {
    // keep the defaults
  }
}

Future<void> _save(void Function(SharedPreferences p) write) async {
  try {
    write(await SharedPreferences.getInstance());
  } catch (_) {
    // the setting still applies for this session
  }
}

Future<void> setTextScale(double v) {
  textScale.value = v;
  return _save((p) => p.setDouble(_kScale, v));
}

Future<void> setReduceMotion(bool v) {
  reduceMotion.value = v;
  return _save((p) => p.setBool(_kMotion, v));
}

Future<void> setRefreshSeconds(int v) {
  refreshSeconds.value = v;
  return _save((p) => p.setInt(_kRefresh, v));
}

Future<void> setHaptics(bool v) {
  hapticsOn.value = v;
  return _save((p) => p.setBool(_kHaptics, v));
}

/// Prices are formatted by plain functions, so after the unit changes every
/// element on screen is marked dirty to pick the new unit up.
void _rebuildEverything() {
  final root = WidgetsBinding.instance.rootElement;
  if (root == null) return;
  void mark(Element e) {
    e.markNeedsBuild();
    e.visitChildren(mark);
  }

  root.visitChildren(mark);
}

Future<void> setUseRial(bool v) {
  useRial.value = v;
  _rebuildEverything();
  return _save((p) => p.setBool(_kRial, v));
}

/// Puts every setting back to its default (the theme is separate).
Future<void> resetSettings() async {
  await setTextScale(1.0);
  await setReduceMotion(false);
  await setRefreshSeconds(60);
  await setHaptics(true);
  await setUseRial(false);
}

/// A light tick for taps, when the user has it on.
void haptic() {
  if (hapticsOn.value) HapticFeedback.selectionClick();
}
