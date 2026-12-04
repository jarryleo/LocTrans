import 'package:flutter/widgets.dart';

/// A language the interface can be shown in.
///
/// [system] follows the device, and the others match the translations in
/// `lib/l10n`. The names are written in the language itself, the way language
/// pickers usually do, so they stay readable whatever the interface language
/// is.
enum AppLanguage {
  system(null, 'System'),
  english('en', 'English'),
  simplifiedChinese('zh', '简体中文'),
  traditionalChinese('zh_Hant', '繁體中文'),
  japanese('ja', '日本語'),
  korean('ko', '한국어'),
  spanish('es', 'Español'),
  french('fr', 'Français'),
  german('de', 'Deutsch'),
  portuguese('pt', 'Português'),
  russian('ru', 'Русский'),
  arabic('ar', 'العربية');

  const AppLanguage(this.code, this.nativeName);

  /// The locale code, or null to follow the device.
  final String? code;

  /// The language's name in itself.
  final String nativeName;

  /// The locale to hand to [MaterialApp], or null to follow the device.
  Locale? get locale => code == null ? null : parseLocale(code!);

  /// Restores a value persisted by [code], falling back to [system].
  static AppLanguage fromCode(String? code) =>
      values.firstWhere((language) => language.code == code, orElse: () => system);

  /// Reads a code such as `zh` or `zh_Hant` as a locale.
  static Locale parseLocale(String code) {
    final parts = code.split('_');
    return parts.length > 1
        ? Locale.fromSubtags(languageCode: parts.first, scriptCode: parts[1])
        : Locale(parts.first);
  }
}

/// Picks the supported locale that matches the device preferences.
///
/// Chinese devices name their script by region rather than by script code, so
/// Taiwan, Hong Kong and Macao get the traditional translation. Everything else
/// follows Flutter's own resolution, except that a device language the app does
/// not speak falls back to English rather than to whichever translation is
/// listed first (which is Arabic).
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  final supportedLocales = supported.toList();
  for (final locale in preferred ?? const <Locale>[]) {
    if (locale.languageCode == 'zh' &&
        const {'TW', 'HK', 'MO'}.contains(locale.countryCode)) {
      return const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
    }
  }
  final resolved = basicLocaleListResolution(preferred, supportedLocales);
  final matched = preferred?.any((locale) => locale.languageCode == resolved.languageCode) ?? false;
  if (matched) return resolved;
  return supportedLocales.firstWhere(
    (locale) => locale.languageCode == 'en',
    orElse: () => supportedLocales.first,
  );
}
