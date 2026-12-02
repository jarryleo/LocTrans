import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'languages.dart';

/// Settings that persist between runs.
class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs);

  final SharedPreferences _prefs;

  static const _themeModeKey = 'themeMode';
  static const _targetLanguageKey = 'targetLanguage';

  ThemeMode _themeMode = ThemeMode.system;
  TargetLanguage _targetLanguage = TargetLanguage.chinese;

  ThemeMode get themeMode => _themeMode;
  TargetLanguage get targetLanguage => _targetLanguage;

  /// Reads the stored values. Call once at startup.
  void load() {
    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == _prefs.getString(_themeModeKey),
      orElse: () => ThemeMode.system,
    );
    _targetLanguage = TargetLanguage.fromName(_prefs.getString(_targetLanguageKey));
  }

  set themeMode(ThemeMode value) {
    if (value == _themeMode) return;
    _themeMode = value;
    unawaited(_prefs.setString(_themeModeKey, value.name));
    notifyListeners();
  }

  set targetLanguage(TargetLanguage value) {
    if (value == _targetLanguage) return;
    _targetLanguage = value;
    unawaited(_prefs.setString(_targetLanguageKey, value.name));
    notifyListeners();
  }
}
