import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loctrans/l10n/app_localizations.dart';
import 'package:loctrans/theme.dart';
import 'package:loctrans/widgets/dictionary_text.dart';

void main() {
  group('parseDictionaryEntry', () {
    test('reads the headword, its pronunciation and every block', () {
      final entry = parseDictionaryEntry(_entry)!;
      expect(entry.headword, 'abandon');
      expect(entry.pronunciation, '/əˈbændən/');
      expect(entry.sections, hasLength(2));

      final verb = entry.sections.first;
      expect(verb.partOfSpeech, 'v.');
      expect(verb.senses, hasLength(2));
      expect(verb.senses.first.number, '1');
      expect(verb.senses.first.gloss, '放弃；抛弃');
      expect(verb.senses.first.example, 'They had to abandon the ship.');
      expect(verb.senses.first.exampleTranslation, '他们不得不弃船。');

      final noun = entry.sections.last;
      expect(noun.partOfSpeech, 'n.');
      // Numbering runs on through the whole entry.
      expect(noun.senses.single.number, '3');
      expect(noun.senses.single.gloss, '放任；纵情');
    });

    test(
      'accepts a part of speech in brackets, alone or on the meaning line',
      () {
        final entry = parseDictionaryEntry('''
单词 /dān cí/

【n.】
1. [n.] 词；单词
例：这是一个单词。
译：This is a word。
''')!;
        expect(entry.sections.single.partOfSpeech, 'n.');
        expect(entry.sections.single.senses, hasLength(1));
        expect(entry.sections.single.senses.single.gloss, '词；单词');
      },
    );

    test('accepts Chinese labels for the example and its translation', () {
      final entry = parseDictionaryEntry('''
word /wɜːd/

n.
1. 单词
例句：What does this word mean?
译文：这个词是什么意思？
''')!;
      final sense = entry.sections.single.senses.single;
      expect(sense.example, 'What does this word mean?');
      expect(sense.exampleTranslation, '这个词是什么意思？');
    });

    test('splits a pair the model wrote on one line', () {
      final entry = parseDictionaryEntry('''
word /wɜːd/

n.
1. 单词
例：What does this word mean? —— 这个词是什么意思？
''')!;
      final sense = entry.sections.single.senses.single;
      expect(sense.example, 'What does this word mean?');
      expect(sense.exampleTranslation, '这个词是什么意思？');
    });

    test('joins a line the model wrapped without adding spaces to Chinese', () {
      final entry = parseDictionaryEntry('''
词 /cí/

n.
1. 语言里最小的可以独立运用的单位，
   也指说话写字时用的字眼。
''')!;
      expect(
        entry.sections.single.senses.single.gloss,
        '语言里最小的可以独立运用的单位，也指说话写字时用的字眼。',
      );
    });

    test('merges a part of speech the model repeated in a second block', () {
      final entry = parseDictionaryEntry('''
run /rʌn/

v.
1. 跑
例：He ran home.
译：他跑回了家。

v.
2. 运行
例：The engine runs well.
译：这台发动机运转良好。
''')!;
      expect(entry.sections, hasLength(1));
      expect(entry.sections.single.partOfSpeech, 'v.');
      expect(entry.sections.single.senses.map((sense) => sense.number), ['1', '2']);
    });

    test('gives up on text that is not an entry', () {
      expect(parseDictionaryEntry('你好。'), isNull);
      expect(parseDictionaryEntry(''), isNull);
      expect(parseDictionaryEntry('abandon /əˈbændən/\n\nv.\n'), isNull);
    });
  });

  group('DictionaryText', () {
    testWidgets('lays the entry out with its headword and blocks', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: DictionaryText(entry: parseDictionaryEntry(_entry)!),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('abandon'), findsOneWidget);
      expect(find.text('/əˈbændən/'), findsOneWidget);
      expect(find.text('v.'), findsOneWidget);
      expect(find.text('n.'), findsOneWidget);
      expect(find.text('放弃；抛弃'), findsOneWidget);
      expect(find.text('They had to abandon the ship.'), findsOneWidget);
      expect(find.text('他们不得不弃船。'), findsOneWidget);
    });
  });
}

const String _entry = '''
abandon /əˈbændən/

v.
1. 放弃；抛弃
例：They had to abandon the ship.
译：他们不得不弃船。
2. 离弃；遗弃（某人）
例：He abandoned his family.
译：他抛弃了自己的家人。

n.
3. 放任；纵情
例：She danced with wild abandon.
译：她纵情地跳舞。
''';
