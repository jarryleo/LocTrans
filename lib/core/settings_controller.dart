import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'languages.dart';
import 'model_spec.dart';

/// Settings that persist between runs.
class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs);

  final SharedPreferences _prefs;

  static const _themeModeKey = 'themeMode';
  static const _targetLanguageKey = 'targetLanguage';
  static const _modelIdKey = 'modelId';

  ThemeMode _themeMode = ThemeMode.system;
  TargetLanguage _targetLanguage = TargetLanguage.chinese;
  String _modelId = ModelCatalog.defaultModel.id;

  ThemeMode get themeMode => _themeMode;
  TargetLanguage get targetLanguage => _targetLanguage;

  /// The model the user selected, kept as its [ModelSpec.id].
  String get modelId => _modelId;

  /// The selected model's catalog entry.
  ModelSpec get model => ModelCatalog.resolve(_modelId);

  /// Reads the stored values. Call once at startup.
  void load() {
    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == _prefs.getString(_themeModeKey),
      orElse: () => ThemeMode.system,
    );
    _targetLanguage = TargetLanguage.fromName(_prefs.getString(_targetLanguageKey));
    _modelId = ModelCatalog.resolve(_prefs.getString(_modelIdKey)).id;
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

  set modelId(String value) {
    if (value == _modelId) return;
    _modelId = ModelCatalog.resolve(value).id;
    unawaited(_prefs.setString(_modelIdKey, _modelId));
    notifyListeners();
  }
}
