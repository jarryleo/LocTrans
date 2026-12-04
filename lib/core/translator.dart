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
  const TranslationTarget(this.language, {this.script = Script.other, this.autoSwitched = false});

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
    return TranslationTarget(TargetLanguage.english, script: script, autoSwitched: true);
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

/// A dictionary entry says more than a translation, so it gets more room and a
/// little more freedom to recall senses.
const GenerationParams wordEntryParams = GenerationParams(
  maxTokens: 2048,
  temp: 0.3,
  topP: 0.9,
  topK: 40,
  penalty: 1,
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
List<LlamaChatMessage> translationMessages(String text, TargetLanguage target) => [
  LlamaChatMessage.fromText(
    role: LlamaChatRole.system,
    text: "You are a professional translator. Translate the user's text into "
        '${target.promptName}. Output only the translation: no explanations, no '
        'notes, no quotes and no extra text. Preserve the original formatting '
        'and line breaks.',
  ),
  LlamaChatMessage.fromText(role: LlamaChatRole.user, text: text),
];

/// A worked entry sent before the user's word, to show the layout a small
/// model cannot be talked into abstractly.
class WordEntryExample {
  const WordEntryExample({required this.word, required this.language, required this.entry});

  /// The headword of the example.
  final String word;

  /// Language the example's meanings are written in.
  final String language;

  /// The example entry itself.
  final String entry;
}

const WordEntryExample _chineseEntryExample = WordEntryExample(
  word: 'book',
  language: 'Simplified Chinese',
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
);

const WordEntryExample _englishEntryExample = WordEntryExample(
  word: '书',
  language: 'English',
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
);

/// The example that matches the direction, so the entry's language is shown
/// rather than only described.
WordEntryExample wordEntryExample(TargetLanguage target) =>
    target == TargetLanguage.english ? _englishEntryExample : _chineseEntryExample;

/// The system prompt for a dictionary entry of one word in [target].
///
/// The layout it asks for is what `parseDictionaryEntry` reads back, so a
/// change here has to be mirrored there.
String wordEntryPrompt(TargetLanguage target, WordEntryExample example) {
  final language = target.promptName;
  return 'You are a dictionary entry writer. The user sends one word. Write '
      'one dictionary entry for that word and nothing else: no greeting, no '
      'explanation.\n'
      '\n'
      'Write the meanings and the 译： lines in $language. The labels 例： and '
      '译： stay in Chinese. The example in the conversation is written in '
      '${example.language}: copy its shape and its line breaks, not its words.\n'
      '\n'
      'Rules:\n'
      '1. First line: the word exactly as the user wrote it, then its '
      'pronunciation — IPA in slashes for English, pinyin with tone marks for '
      'Chinese, romaji for Japanese, romanization for Korean, the usual '
      'transliteration otherwise.\n'
      '2. One block per part of speech, its abbreviation alone on a line: n. v. '
      'adj. adv. prep. pron. num. art. int. phr. Use only the parts of speech '
      'the word really has — usually one or two, never a list.\n'
      '3. Number the meanings 1., 2., 3. … through the whole entry, one per '
      'line, most common first, short glosses joined with "；", at most three '
      'per block.\n'
      '4. Under every meaning: a 例： line in the word\'s own language, then a '
      '译： line in $language.\n'
      '5. One blank line between blocks. No markdown, no bold, no quotes, no '
      'extra text. Keep the entry under 350 words. Use the example only for its '
      'shape: describe the user\'s word, never the example\'s word.';
}

/// The messages sent for a dictionary entry of [word] in [target].
///
/// The example is a user turn and the entry it produced, so the model finishes
/// the pattern instead of reading a description of it.
List<LlamaChatMessage> wordEntryMessages(String word, TargetLanguage target) {
  final example = wordEntryExample(target);
  return [
    LlamaChatMessage.fromText(role: LlamaChatRole.system, text: wordEntryPrompt(target, example)),
    LlamaChatMessage.fromText(role: LlamaChatRole.user, text: example.word),
    LlamaChatMessage.fromText(role: LlamaChatRole.assistant, text: example.entry),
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
