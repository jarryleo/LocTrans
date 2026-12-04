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
      expect(
        resolveTarget('今日は', TargetLanguage.chinese).language,
        TargetLanguage.chinese,
      );
      expect(
        resolveTarget('안녕', TargetLanguage.chinese).language,
        TargetLanguage.chinese,
      );
    });
  });

  group('looksLikeWord', () {
    test('accepts one word in the scripts the app translates', () {
      expect(looksLikeWord('abandon'), isTrue);
      expect(looksLikeWord('  Hello  '), isTrue);
      expect(looksLikeWord("don't"), isTrue);
      expect(looksLikeWord('e-mail'), isTrue);
      expect(looksLikeWord('翻译'), isTrue);
      expect(looksLikeWord('一举两得'), isTrue);
      expect(looksLikeWord('こんにちは'), isTrue);
      expect(looksLikeWord('안녕하세요'), isTrue);
    });

    test('turns down sentences, phrases and anything with digits', () {
      expect(looksLikeWord('Hello, world!'), isFalse);
      expect(looksLikeWord('hello world'), isFalse);
      expect(looksLikeWord('今天天气不错'), isFalse);
      expect(looksLikeWord('你好，世界'), isFalse);
      expect(looksLikeWord('2026'), isFalse);
      expect(looksLikeWord('3D'), isFalse);
      expect(looksLikeWord(''), isFalse);
      expect(looksLikeWord('   '), isFalse);
    });
  });

  group('wordEntryMessages', () {
    test('shows a worked entry, then asks for the user\'s word', () {
      final messages = wordEntryMessages('放弃', TargetLanguage.english);
      expect(messages, hasLength(4));
      expect(messages.first.role, LlamaChatRole.system);
      expect(messages.first.content, contains('English'));
      expect(messages.first.content, contains('dictionary'));
      expect(messages.first.content, contains('例：'));
      expect(messages.first.content, contains('译：'));
      // The example turn is in the same direction as the answer.
      expect(messages[1].role, LlamaChatRole.user);
      expect(messages[1].content, '书');
      expect(messages[2].role, LlamaChatRole.assistant);
      expect(messages[2].content, contains('book; volume'));
      expect(messages.last.role, LlamaChatRole.user);
      expect(messages.last.content, '放弃');
    });

    test('follows the direction with the example it shows', () {
      expect(wordEntryExample(TargetLanguage.chinese).word, 'book');
      expect(wordEntryExample(TargetLanguage.chinese).entry, contains('书；书籍'));
      expect(
        wordEntryExample(TargetLanguage.english, chineseSource: true).word,
        '书',
      );
      expect(
        wordEntryExample(TargetLanguage.english, chineseSource: true).entry,
        contains('book; volume'),
      );
      // A word in another language is shown a sample where the 例： and 译： lines
      // differ in language, which is what keeps the answer from coming back
      // Chinese.
      final other = wordEntryExample(TargetLanguage.english);
      expect(other.word, 'ferme');
      expect(other.entry, contains('例：Elle travaille dans une ferme.'));
      expect(other.entry, contains('译：She works on a farm.'));
      expect(other.entry, isNot(contains('to book')));
    });

    test('writes every example in the language it asks the answer in', () {
      // A sample in another language is what made every target come back in
      // Chinese, so each target's sample has to be its own.
      expect(wordEntryExample(TargetLanguage.japanese).entry, contains('本；書物'));
      expect(wordEntryExample(TargetLanguage.korean).entry, contains('책；서적'));
      expect(
        wordEntryExample(TargetLanguage.french).entry,
        contains('livre；ouvrage'),
      );
      expect(
        wordEntryExample(TargetLanguage.german).entry,
        contains('Buch；Werk'),
      );
      expect(
        wordEntryExample(TargetLanguage.spanish).entry,
        contains('libro；obra'),
      );
      expect(
        wordEntryExample(TargetLanguage.italian).entry,
        contains('libro；opera'),
      );
      expect(
        wordEntryExample(TargetLanguage.russian).entry,
        contains('книга；издание'),
      );
      expect(
        wordEntryExample(TargetLanguage.vietnamese).entry,
        contains('sách；ấn phẩm'),
      );
      // The Chinese target still gets Chinese glosses from an English word.
      expect(
        wordEntryExample(TargetLanguage.chinese).entry,
        contains('1. 书；书籍'),
      );
    });

    test('matches the sample to the word\'s own language', () {
      final fromChinese = wordEntryExample(
        TargetLanguage.japanese,
        chineseSource: true,
      );
      expect(fromChinese.word, '书');
      expect(fromChinese.entry, contains('例：她在火车上读了一本书。'));

      final fromEnglish = wordEntryExample(
        TargetLanguage.japanese,
        chineseSource: false,
      );
      expect(fromEnglish.word, 'book');
      expect(fromEnglish.entry, contains('例：She read a book on the train.'));
    });

    test('keeps the entry labels Chinese whatever the target', () {
      final prompt = wordEntryPrompt(TargetLanguage.japanese);
      expect(prompt, contains('Japanese'));
      expect(prompt, contains('例：'));
      expect(prompt, contains('译：'));
      expect(prompt, contains('IPA'));
    });

    test('chooses a pronunciation scheme from the source script', () {
      expect(
        wordEntryPrompt(TargetLanguage.english, source: Script.han),
        contains('pinyin with tone marks'),
      );
      expect(
        wordEntryPrompt(TargetLanguage.chinese, source: Script.kana),
        contains('romaji'),
      );
      expect(
        wordEntryPrompt(TargetLanguage.chinese, source: Script.hangul),
        contains('Revised Romanization'),
      );
    });

    test(
      'bounds the entry and asks for matching examples and clean stopping',
      () {
        final prompt = wordEntryPrompt(TargetLanguage.chinese);
        expect(prompt, contains('part of speech'));
        expect(prompt, contains('at most two parts of speech'));
        expect(prompt, contains('one or two common senses'));
        expect(prompt, contains('Number senses continuously'));
        expect(prompt, contains('same sense and part of speech'));
        expect(prompt, contains('Stop immediately after the last 译： line'));
      },
    );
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
      final prompt = translationMessages(
        'Hi',
        TargetLanguage.english,
      ).first.content;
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

    test('removes a code fence around the reply', () {
      expect(cleanTranslation('```\n你好。\n```'), '你好。');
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
