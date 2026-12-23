import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'progress_provider.dart';

const _darkModeKey = 'dark_mode_enabled';
const _ghostDemoSeenKey = 'ghost_demo_seen';
const _hapticsEnabledKey = 'haptics_enabled';
const _soundEnabledKey = 'sound_enabled';

class SettingsState {
  const SettingsState({
    required this.darkMode,
    required this.ghostDemoSeen,
    required this.hapticsEnabled,
    required this.soundEnabled,
  });

  final bool darkMode;
  final bool ghostDemoSeen;
  final bool hapticsEnabled;
  final bool soundEnabled;
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier(this._prefs)
    : super(
        SettingsState(
          darkMode: _prefs.getBool(_darkModeKey) ?? false,
          ghostDemoSeen: _prefs.getBool(_ghostDemoSeenKey) ?? false,
          hapticsEnabled: _prefs.getBool(_hapticsEnabledKey) ?? true,
          soundEnabled: _prefs.getBool(_soundEnabledKey) ?? true,
        ),
      );

  final SharedPreferences _prefs;

  SettingsState _copy({
    bool? darkMode,
    bool? ghostDemoSeen,
    bool? hapticsEnabled,
    bool? soundEnabled,
  }) {
    return SettingsState(
      darkMode: darkMode ?? state.darkMode,
      ghostDemoSeen: ghostDemoSeen ?? state.ghostDemoSeen,
      hapticsEnabled: hapticsEnabled ?? state.hapticsEnabled,
      soundEnabled: soundEnabled ?? state.soundEnabled,
    );
  }

  Future<void> setDarkMode(bool enabled) async {
    state = _copy(darkMode: enabled);
    await _prefs.setBool(_darkModeKey, enabled);
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    state = _copy(hapticsEnabled: enabled);
    await _prefs.setBool(_hapticsEnabledKey, enabled);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    state = _copy(soundEnabled: enabled);
    await _prefs.setBool(_soundEnabledKey, enabled);
  }

  Future<void> markGhostDemoSeen() async {
    if (state.ghostDemoSeen) return;
    state = _copy(ghostDemoSeen: true);
    await _prefs.setBool(_ghostDemoSeenKey, true);
  }

  Future<void> resetGhostDemo() async {
    state = _copy(ghostDemoSeen: false);
    await _prefs.setBool(_ghostDemoSeenKey, false);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) {
    final prefs = ref.watch(sharedPreferencesProvider);
    return SettingsNotifier(prefs);
  },
);

final themeModeProvider = Provider<ThemeMode>((ref) {
  final dark = ref.watch(settingsProvider).darkMode;
  return dark ? ThemeMode.dark : ThemeMode.light;
});
