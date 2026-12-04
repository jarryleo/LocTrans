import 'package:llamadart/llamadart.dart';

import 'languages.dart';

/// Writing systems that decide a translation's direction.
enum Script {
  /// Chinese characters, shared by a few languages but taken as Chinese here.
  han('中文'),

  /// Hiragana or katakana, which mark Japanese.
  kana('日语'),

  /// Hangul, which marks Korean.
  hangul('韩语'),

  /// Anything else, mostly Latin script.
  other('原文');

  const Script(this.label);

  /// Name shown when describing the detected source of a translation.
  final String label;
}

final RegExp _hangul = RegExp(r'[\uAC00-\uD7AF\u1100-\u11FF\u3130-\u318F]');
final RegExp _kana = RegExp(r'[\u3040-\u309F\u30A0-\u30FF\u31F0-\u31FF]');
final RegExp _han = RegExp(r'[\u3400-\u4DBF\u4E00-\u9FFF\uF900-\uFAFF]');

/// Tells which script [text] is written in, as far as picking a direction
/// needs. Kana and Hangul win over Han because Japanese and Korean mix them
/// with Chinese characters.
Script detectScript(String text) {
  if (_hangul.hasMatch(text)) return Script.hangul;
  if (_kana.hasMatch(text)) return Script.kana;
  if (_han.hasMatch(text)) return Script.han;
  return Script.other;
}

/// The language a translation should be written in.
class TranslationTarget {
  const TranslationTarget(
    this.language, {
    this.script = Script.other,
    this.autoSwitched = false,
  });

  final TargetLanguage language;

  /// Script detected in the source text.
  final Script script;

  /// Whether Chinese input was redirected to English because the selected
  /// target language was Chinese as well.
  final bool autoSwitched;
}

/// Applies the user's [selected] language to [text].
///
/// Chinese goes to English when the selection is Chinese, so the tool works in
/// both directions without touching the menu. Any other selection is honored.
TranslationTarget resolveTarget(String text, TargetLanguage selected) {
  final script = detectScript(text);
  if (script == Script.han && selected == TargetLanguage.chinese) {
    return TranslationTarget(
      TargetLanguage.english,
      script: script,
      autoSwitched: true,
    );
  }
  return TranslationTarget(selected, script: script);
}

/// Low temperature keeps a translation faithful. The repeat penalty is off
/// because a translation repeats whatever its source repeats.
const GenerationParams translationParams = GenerationParams(
  maxTokens: 1536,
  temp: 0.2,
  topP: 0.9,
  topK: 40,
  penalty: 1,
);

/// A short, deterministic budget keeps a small model from padding an entry or
/// repeating its last block. Four senses with examples fit comfortably here.
const GenerationParams wordEntryParams = GenerationParams(
  maxTokens: 512,
  temp: 0.1,
  topP: 0.9,
  topK: 40,
  penalty: 1.05,
);

/// Letters accepted inside a word, for the scripts the app translates.
const String _letters =
    r'A-Za-z\u00C0-\u024F\u0370-\u03FF\u0400-\u04FF\u0590-\u05FF'
    r'\u0600-\u06FF\u0900-\u097F\u0E00-\u0E7F\u0F00-\u0FFF'
    r'\u3040-\u30FF\u31F0-\u31FF\u3400-\u4DBF\u4E00-\u9FFF'
    r'\uF900-\uFAFF\uAC00-\uD7AF\u1100-\u11FF\u3130-\u318F';

/// A whole word: letters only, with an apostrophe, hyphen or middle dot
/// allowed inside. Digits, spaces and punctuation all mean "not a word".
final RegExp _wordShape = RegExp("^[$_letters][$_letters'’\\-·]*\$");

/// The longest input still looked up as a word, by script.
const Map<Script, int> _maxWordLength = {
  // A word or a four-character idiom.
  Script.han: 4,
  // A katakana loanword or an inflected verb can run longer than a kanji word.
  Script.kana: 10,
  Script.hangul: 8,
  Script.other: 24,
};

/// Whether [text] is a single word worth a dictionary entry rather than a
/// sentence to translate.
///
/// The input has to be one unbroken run of letters, short enough to be a word
/// in its script. "abandon", "don't", "e-mail" and "翻译" pass;
/// "Hello, world!", "今天天气不错" and anything with digits do not.
bool looksLikeWord(String text) {
  final word = text.trim();
  if (word.isEmpty || word.length > 32) return false;
  if (!_wordShape.hasMatch(word)) return false;
  return word.length <= _maxWordLength[detectScript(word)]!;
}

/// The messages sent for a translation of [text] into [target].
List<LlamaChatMessage> translationMessages(
  String text,
  TargetLanguage target,
) => [
  LlamaChatMessage.fromText(
    role: LlamaChatRole.system,
    text:
        "You are a professional translator. Translate the user's text into "
        '${target.promptName}. Output only the translation: no explanations, no '
        'notes, no quotes and no extra text. Preserve the original formatting '
        'and line breaks.',
  ),
  LlamaChatMessage.fromText(role: LlamaChatRole.user, text: text),
];

/// A worked entry sent before the user's word, to show the layout a small
/// model cannot be talked into abstractly.
class WordEntryExample {
  const WordEntryExample({required this.word, required this.entry});

  /// The headword of the example.
  final String word;

  /// The example entry itself.
  final String entry;
}

/// Samples for a word written in Chinese: a Chinese headword, Chinese example
/// sentences, and the meanings in each target language.
///
/// A sample in one language is what made the model answer a different target
/// in that language, so the sample has to match both the word and the answer.
const Map<TargetLanguage, WordEntryExample> _fromChinese = {
  TargetLanguage.english: WordEntryExample(
    word: '书',
    entry: '''
书 /shū/

n.
1. book; volume
例：她在火车上读了一本书。
译：She read a book on the train.

v.
2. write; write out
例：他书写得很工整。
译：He writes neatly.''',
  ),
  TargetLanguage.japanese: WordEntryExample(
    word: '书',
    entry: '''
书 /shū/

n.
1. 本；書物
例：她在火车上读了一本书。
译：彼女は電車の中で本を読んだ。

v.
2. 書く；記す
例：他书写得很工整。
译：彼はとてもきれいな字を書く。''',
  ),
  TargetLanguage.korean: WordEntryExample(
    word: '书',
    entry: '''
书 /shū/

n.
1. 책；서적
例：她在火车上读了一本书。
译：그녀는 기차에서 책을 한 권 읽었다.

v.
2. 쓰다；적다
例：他书写得很工整。
译：그는 글씨를 아주 깔끔하게 쓴다.''',
  ),
  TargetLanguage.french: WordEntryExample(
    word: '书',
    entry: '''
书 /shū/

n.
1. livre；ouvrage
例：她在火车上读了一本书。
译：Elle a lu un livre dans le train.

v.
2. écrire；rédiger
例：他书写得很工整。
译：Il écrit très proprement.''',
  ),
  TargetLanguage.german: WordEntryExample(
    word: '书',
    entry: '''
书 /shū/

n.
1. Buch；Werk
例：她在火车上读了一本书。
译：Sie las im Zug ein Buch.

v.
2. schreiben；verfassen
例：他书写得很工整。
译：Er schreibt sehr ordentlich.''',
  ),
  TargetLanguage.spanish: WordEntryExample(
    word: '书',
    entry: '''
书 /shū/

n.
1. libro；obra
例：她在火车上读了一本书。
译：Ella leyó un libro en el tren.

v.
2. escribir；redactar
例：他书写得很工整。
译：Él escribe con mucha limpieza.''',
  ),
  TargetLanguage.portuguese: WordEntryExample(
    word: '书',
    entry: '''
书 /shū/

n.
1. livro；obra
例：她在火车上读了一本书。
译：Ela leu um livro no trem.

v.
2. escrever；redigir
例：他书写得很工整。
译：Ele escreve com muita clareza.''',
  ),
  TargetLanguage.italian: WordEntryExample(
    word: '书',
    entry: '''
书 /shū/

n.
1. libro；opera
例：她在火车上读了一本书。
译：Ha letto un libro sul treno.

v.
2. scrivere；redigere
例：他书写得很工整。
译：Scrive in modo molto ordinato.''',
  ),
  TargetLanguage.russian: WordEntryExample(
    word: '书',
    entry: '''
书 /shū/

n.
1. книга；издание
例：她在火车上读了一本书。
译：Она читала книгу в поезде.

v.
2. писать；записывать
例：他书写得很工整。
译：Он пишет очень аккуратно.''',
  ),
  TargetLanguage.arabic: WordEntryExample(
    word: '书',
    entry: '''
书 /shū/

n.
1. كتاب؛ مؤلَّف
例：她在火车上读了一本书。
译：قرأت كتابًا في القطار.

v.
2. يكتب؛ يدوّن
例：他书写得很工整。
译：يكتب بخط أنيق جدًا.''',
  ),
  TargetLanguage.thai: WordEntryExample(
    word: '书',
    entry: '''
书 /shū/

n.
1. หนังสือ；ตำรา
例：她在火车上读了一本书。
译：เธออ่านหนังสือบนรถไฟ

v.
2. เขียน；จด
例：他书写得很工整。
译：เขาเขียนตัวหนังสือได้เรียบร้อยมาก''',
  ),
  TargetLanguage.vietnamese: WordEntryExample(
    word: '书',
    entry: '''
书 /shū/

n.
1. sách；ấn phẩm
例：她在火车上读了一本书。
译：Cô ấy đọc một cuốn sách trên tàu.

v.
2. viết；ghi chép
例：他书写得很工整。
译：Anh ấy viết chữ rất gọn gàng.''',
  ),
  TargetLanguage.indonesian: WordEntryExample(
    word: '书',
    entry: '''
书 /shū/

n.
1. buku；kitab
例：她在火车上读了一本书。
译：Dia membaca sebuah buku di kereta.

v.
2. menulis；mencatat
例：他书写得很工整。
译：Dia menulis dengan sangat rapi.''',
  ),
};

/// Samples for a word in any other language: an English headword, English
/// example sentences, and the meanings in each target language.
///
/// The word's own language cannot be known here, so English stands in for it;
/// what matters is that the 译： lines are in the target, not in Chinese. The
/// English target is the exception: its sample is French, because an all-English
/// sample made the model write the 译： line in Chinese. Its accurate noun and
/// adjective blocks keep the two-block layout without teaching a false verb.
const Map<TargetLanguage, WordEntryExample> _fromOther = {
  TargetLanguage.chinese: WordEntryExample(
    word: 'book',
    entry: '''
book /bʊk/

n.
1. 书；书籍
例：She read a book on the train.
译：她在火车上读了一本书。

v.
2. 预订
例：We booked a table for two.
译：我们订了一张两人的桌子。''',
  ),
  TargetLanguage.english: WordEntryExample(
    word: 'ferme',
    entry: '''
ferme /fɛʁm/

n.
1. farm
例：Elle travaille dans une ferme.
译：She works on a farm.

adj.
2. firm; steady
例：Il garde une voix ferme.
译：He keeps a steady voice.''',
  ),
  TargetLanguage.japanese: WordEntryExample(
    word: 'book',
    entry: '''
book /bʊk/

n.
1. 本；書物
例：She read a book on the train.
译：彼女は電車の中で本を読んだ。

v.
2. 予約する
例：We booked a table for two.
译：私たちは二人用の席を予約した。''',
  ),
  TargetLanguage.korean: WordEntryExample(
    word: 'book',
    entry: '''
book /bʊk/

n.
1. 책；서적
例：She read a book on the train.
译：그녀는 기차에서 책을 한 권 읽었다.

v.
2. 예약하다
例：We booked a table for two.
译：우리는 두 명을 위한 테이블을 예약했다.''',
  ),
  TargetLanguage.french: WordEntryExample(
    word: 'book',
    entry: '''
book /bʊk/

n.
1. livre；ouvrage
例：She read a book on the train.
译：Elle a lu un livre dans le train.

v.
2. réserver
例：We booked a table for two.
译：Nous avons réservé une table pour deux.''',
  ),
  TargetLanguage.german: WordEntryExample(
    word: 'book',
    entry: '''
book /bʊk/

n.
1. Buch；Werk
例：She read a book on the train.
译：Sie las im Zug ein Buch.

v.
2. buchen；reservieren
例：We booked a table for two.
译：Wir haben einen Tisch für zwei reserviert.''',
  ),
  TargetLanguage.spanish: WordEntryExample(
    word: 'book',
    entry: '''
book /bʊk/

n.
1. libro；obra
例：She read a book on the train.
译：Ella leyó un libro en el tren.

v.
2. reservar
例：We booked a table for two.
译：Reservamos una mesa para dos.''',
  ),
  TargetLanguage.portuguese: WordEntryExample(
    word: 'book',
    entry: '''
book /bʊk/

n.
1. livro；obra
例：She read a book on the train.
译：Ela leu um livro no trem.

v.
2. reservar
例：We booked a table for two.
译：Reservamos uma mesa para dois.''',
  ),
  TargetLanguage.italian: WordEntryExample(
    word: 'book',
    entry: '''
book /bʊk/

n.
1. libro；opera
例：She read a book on the train.
译：Ha letto un libro sul treno.

v.
2. prenotare
例：We booked a table for two.
译：Abbiamo prenotato un tavolo per due.''',
  ),
  TargetLanguage.russian: WordEntryExample(
    word: 'book',
    entry: '''
book /bʊk/

n.
1. книга；издание
例：She read a book on the train.
译：Она читала книгу в поезде.

v.
2. бронировать；заказывать
例：We booked a table for two.
译：Мы заказали столик на двоих.''',
  ),
  TargetLanguage.arabic: WordEntryExample(
    word: 'book',
    entry: '''
book /bʊk/

n.
1. كتاب؛ مؤلَّف
例：She read a book on the train.
译：قرأت كتابًا في القطار.

v.
2. يحجز
例：We booked a table for two.
译：حجزنا طاولة لشخصين.''',
  ),
  TargetLanguage.thai: WordEntryExample(
    word: 'book',
    entry: '''
book /bʊk/

n.
1. หนังสือ；ตำรา
例：She read a book on the train.
译：เธออ่านหนังสือบนรถไฟ

v.
2. จอง
例：We booked a table for two.
译：เราจองโต๊ะสำหรับสองคน''',
  ),
  TargetLanguage.vietnamese: WordEntryExample(
    word: 'book',
    entry: '''
book /bʊk/

n.
1. sách；ấn phẩm
例：She read a book on the train.
译：Cô ấy đọc một cuốn sách trên tàu.

v.
2. đặt trước
例：We booked a table for two.
译：Chúng tôi đặt một bàn cho hai người.''',
  ),
  TargetLanguage.indonesian: WordEntryExample(
    word: 'book',
    entry: '''
book /bʊk/

n.
1. buku；kitab
例：She read a book on the train.
译：Dia membaca sebuah buku di kereta.

v.
2. memesan
例：We booked a table for two.
译：Kami memesan meja untuk dua orang.''',
  ),
};

/// The sample that matches both the word and the target, so the entry's
/// language and the example sentence's language are shown, not described.
WordEntryExample wordEntryExample(
  TargetLanguage target, {
  bool chineseSource = false,
}) {
  if (chineseSource) {
    return _fromChinese[target] ?? _fromChinese[TargetLanguage.english]!;
  }
  return _fromOther[target] ??
      _fromChinese[target] ??
      _fromChinese[TargetLanguage.english]!;
}

/// The system prompt for a dictionary entry of one word in [target].
///
/// The layout it asks for is what `parseDictionaryEntry` reads back, so a
/// change here has to be mirrored there.
String wordEntryPrompt(TargetLanguage target, {Script source = Script.other}) {
  final language = target.promptName;
  final pronunciation = switch (source) {
    Script.han => 'pinyin with tone marks in slashes',
    Script.kana => 'romaji in slashes',
    Script.hangul => 'Revised Romanization in slashes',
    Script.other => 'IPA in slashes',
  };
  return 'You write concise dictionary entries. Return only an entry for the '
      'user\'s word. Follow the worked example\'s layout, but never reuse its '
      'content.\n'
      '\n'
      'Line 1 starts with the complete headword exactly as supplied, then '
      '$pronunciation. Never abbreviate, translate or replace the headword. '
      'Use one part of speech unless a second is also common and important for '
      'this exact headword; never add one just to match the example. Use at '
      'most two parts of speech and one or two common senses per part. Never '
      'invent a part of speech or sense. Put each part-of-speech abbreviation '
      '(n., v., adj., etc.) alone on a line.\n'
      '\n'
      'Number senses continuously from 1. through the whole entry. Immediately '
      'after every sense, write exactly one 例： line and one 译： line. The 例： '
      'sentence must be in the headword\'s language and use the headword, or '
      'its normal inflection, with that same sense and part of speech. Write '
      'every sense and every 译： '
      'sentence in $language only, never in Chinese unless $language is '
      'Chinese.\n'
      '\n'
      'Separate parts of speech with one blank line. Use no markdown, quotes, '
      'notes or extra labels. Stop immediately after the last 译： line. Do not '
      'repeat a block or add an empty 例： or 译： label.';
}

/// The messages sent for a dictionary entry of [word] in [target].
///
/// The example is a user turn and the entry it produced, so the model finishes
/// the pattern instead of reading a description of it.
List<LlamaChatMessage> wordEntryMessages(String word, TargetLanguage target) {
  final source = detectScript(word);
  final example = wordEntryExample(target, chineseSource: source == Script.han);
  return [
    LlamaChatMessage.fromText(
      role: LlamaChatRole.system,
      text: wordEntryPrompt(target, source: source),
    ),
    LlamaChatMessage.fromText(role: LlamaChatRole.user, text: example.word),
    LlamaChatMessage.fromText(
      role: LlamaChatRole.assistant,
      text: example.entry,
    ),
    LlamaChatMessage.fromText(role: LlamaChatRole.user, text: word),
  ];
}

final RegExp _thinkBlock = RegExp(r'<think>[\s\S]*?(?:</think>|$)');

/// Lines a model wraps a reply in, such as a markdown code fence.
final RegExp _codeFence = RegExp(r'^[ \t]*```[^\n]*$', multiLine: true);

/// Strips what a model may put around a translation: a reasoning block, left
/// over or cut short, a code fence, and surrounding whitespace.
String cleanTranslation(String raw) =>
    raw.replaceAll(_thinkBlock, '').replaceAll(_codeFence, '').trim();
