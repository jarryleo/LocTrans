import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';
import 'languages.dart';
import 'load_mode.dart';
import 'model_spec.dart';

/// Settings that persist between runs.
class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs);

  final SharedPreferences _prefs;

  static const _themeModeKey = 'themeMode';
  static const _targetLanguageKey = 'targetLanguage';
  static const _modelIdKey = 'modelId';
  static const _appLanguageKey = 'appLanguage';
  static const _loadModeKey = 'loadMode';

  ThemeMode _themeMode = ThemeMode.system;
  TargetLanguage _targetLanguage = TargetLanguage.chinese;
  AppLanguage _appLanguage = AppLanguage.system;
  String _modelId = ModelCatalog.defaultModel.id;
  LoadMode _loadMode = LoadMode.auto;

  ThemeMode get themeMode => _themeMode;
  TargetLanguage get targetLanguage => _targetLanguage;

  /// The language the interface is shown in, or [AppLanguage.system] to follow
  /// the device.
  AppLanguage get appLanguage => _appLanguage;

  /// The locale for the interface, or null when it follows the device.
  Locale? get locale => _appLanguage.locale;

  /// The model the user selected, kept as its [ModelSpec.id].
  String get modelId => _modelId;

  /// The selected model's catalog entry.
  ModelSpec get model => ModelCatalog.resolve(_modelId);

  /// Where the user asked the model to run, kept as a [LoadMode] name.
  LoadMode get loadMode => _loadMode;

  /// Reads the stored values. Call once at startup.
  void load() {
    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == _prefs.getString(_themeModeKey),
      orElse: () => ThemeMode.system,
    );
    _targetLanguage = TargetLanguage.fromName(_prefs.getString(_targetLanguageKey));
    _appLanguage = AppLanguage.fromCode(_prefs.getString(_appLanguageKey));
    _modelId = ModelCatalog.resolve(_prefs.getString(_modelIdKey)).id;
    _loadMode = LoadMode.fromName(_prefs.getString(_loadModeKey));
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

  set appLanguage(AppLanguage value) {
    if (value == _appLanguage) return;
    _appLanguage = value;
    unawaited(_prefs.setString(_appLanguageKey, value.code ?? 'system'));
    notifyListeners();
  }

  set modelId(String value) {
    if (value == _modelId) return;
    _modelId = ModelCatalog.resolve(value).id;
    unawaited(_prefs.setString(_modelIdKey, _modelId));
    notifyListeners();
  }

  set loadMode(LoadMode value) {
    if (value == _loadMode) return;
    _loadMode = value;
    unawaited(_prefs.setString(_loadModeKey, value.name));
    notifyListeners();
  }
}
