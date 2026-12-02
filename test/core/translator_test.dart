import 'package:flutter_test/flutter_test.dart';
import 'package:llamadart/llamadart.dart';
import 'package:loctrans/core/languages.dart';
import 'package:loctrans/core/translator.dart';

void main() {
  group('detectScript', () {
    test('recognizes the writing systems that pick a direction', () {
      expect(detectScript('Hello, world!'), Script.other);
      expect(detectScript('你好，世界'), Script.han);
      expect(detectScript('こんにちは'), Script.kana);
      expect(detectScript('안녕하세요'), Script.hangul);
    });

    test('lets kana and hangul win over Chinese characters', () {
      // Japanese and Korean mix Chinese characters into their own script.
      expect(detectScript('今日はいい天気ですね'), Script.kana);
      expect(detectScript('한국어와 漢字'), Script.hangul);
    });

    test('finds a script among other characters', () {
      expect(detectScript('这个 API 的 latency 太高了'), Script.han);
      expect(detectScript('1234 !?  '), Script.other);
    });
  });

  group('resolveTarget', () {
    test('translates into the selected language by default', () {
      final target = resolveTarget('Hello', TargetLanguage.chinese);
      expect(target.language, TargetLanguage.chinese);
      expect(target.autoSwitched, isFalse);
    });

    test('sends Chinese to English when Chinese is selected', () {
      final target = resolveTarget('你好', TargetLanguage.chinese);
      expect(target.language, TargetLanguage.english);
      expect(target.autoSwitched, isTrue);
      expect(target.script, Script.han);
    });

    test('honors another selection for Chinese input', () {
      final target = resolveTarget('你好', TargetLanguage.japanese);
      expect(target.language, TargetLanguage.japanese);
      expect(target.autoSwitched, isFalse);
    });

    test('still translates Japanese and Korean into Chinese', () {
      expect(resolveTarget('今日は', TargetLanguage.chinese).language, TargetLanguage.chinese);
      expect(resolveTarget('안녕', TargetLanguage.chinese).language, TargetLanguage.chinese);
    });
  });

  group('translationMessages', () {
    test('names the target language and passes the text unchanged', () {
      const text = '  Keep this\nas is.  ';
      final messages = translationMessages(text, TargetLanguage.japanese);
      expect(messages, hasLength(2));
      expect(messages.first.role, LlamaChatRole.system);
      expect(messages.first.content, contains('Japanese'));
      expect(messages.last.role, LlamaChatRole.user);
      expect(messages.last.content, text);
    });

    test('asks for nothing but the translation', () {
      final prompt = translationMessages('Hi', TargetLanguage.english).first.content;
      expect(prompt, contains('Output only the translation'));
    });
  });

  group('cleanTranslation', () {
    test('removes a reasoning block and surrounding whitespace', () {
      expect(cleanTranslation('  <think>用户想要翻译。</think>你好。  '), '你好。');
    });

    test('removes a reasoning block cut off before it closed', () {
      expect(cleanTranslation('<think>still thinking about it'), '');
    });

    test('keeps line breaks and inner spacing', () {
      const text = '第一行\n\n  第二行';
      expect(cleanTranslation(text), text);
    });

    test('leaves ordinary text alone', () {
      expect(cleanTranslation('Hello there'), 'Hello there');
    });
  });

  group('TargetLanguage.fromName', () {
    test('restores a stored language', () {
      expect(TargetLanguage.fromName('english'), TargetLanguage.english);
      expect(TargetLanguage.fromName('japanese'), TargetLanguage.japanese);
    });

    test('falls back to Chinese for an unknown or missing name', () {
      expect(TargetLanguage.fromName('klingon'), TargetLanguage.chinese);
      expect(TargetLanguage.fromName(null), TargetLanguage.chinese);
    });
  });
}
