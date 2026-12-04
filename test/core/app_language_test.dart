import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loctrans/core/app_language.dart';
import 'package:loctrans/core/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppLanguage', () {
    test('maps codes to locales, including a script', () {
      expect(AppLanguage.system.locale, isNull);
      expect(AppLanguage.english.locale, const Locale('en'));
      expect(
        AppLanguage.traditionalChinese.locale,
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      );
    });

    test('reads a stored code back, and falls back to the device', () {
      expect(AppLanguage.fromCode('ja'), AppLanguage.japanese);
      expect(AppLanguage.fromCode('zh_Hant'), AppLanguage.traditionalChinese);
      expect(AppLanguage.fromCode('system'), AppLanguage.system);
      expect(AppLanguage.fromCode(null), AppLanguage.system);
      expect(AppLanguage.fromCode('unknown'), AppLanguage.system);
    });
  });

  group('resolveAppLocale', () {
    final supported = [
      const Locale('ar'),
      const Locale('de'),
      const Locale('en'),
      const Locale('zh'),
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    ];

    test('gives traditional Chinese to Taiwan, Hong Kong and Macao devices', () {
      const traditional = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
      for (final region in ['TW', 'HK', 'MO']) {
        expect(resolveAppLocale([Locale.fromSubtags(languageCode: 'zh', countryCode: region)], supported),
            traditional);
      }
      expect(resolveAppLocale([const Locale('zh', 'CN')], supported), const Locale('zh'));
    });

    test('honours a supported device language', () {
      expect(resolveAppLocale([const Locale('de', 'AT')], supported), const Locale('de'));
      expect(resolveAppLocale([const Locale('en', 'GB')], supported), const Locale('en'));
    });

    test('falls back to English for a language the app does not have', () {
      expect(resolveAppLocale([const Locale('it', 'IT')], supported), const Locale('en'));
      expect(resolveAppLocale(const [], supported), const Locale('en'));
      expect(resolveAppLocale(null, supported), const Locale('en'));
    });
  });

  group('SettingsController.appLanguage', () {
    test('follows the device until a language is chosen, then persists it', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsController(prefs)..load();

      expect(settings.appLanguage, AppLanguage.system);
      expect(settings.locale, isNull);

      settings.appLanguage = AppLanguage.japanese;
      expect(settings.locale, const Locale('ja'));
      expect(prefs.getString('appLanguage'), 'ja');

      settings.appLanguage = AppLanguage.system;
      expect(settings.locale, isNull);
      expect(prefs.getString('appLanguage'), 'system');
    });

    test('restores a stored language on load', () async {
      SharedPreferences.setMockInitialValues({'appLanguage': 'fr'});
      final settings = SettingsController(await SharedPreferences.getInstance())..load();
      expect(settings.appLanguage, AppLanguage.french);
    });
  });
}
