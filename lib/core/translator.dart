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

final RegExp _thinkBlock = RegExp(r'<think>[\s\S]*?(?:</think>|$)');

/// Strips what a model may put around a translation: a reasoning block, left
/// over or cut short, and surrounding whitespace.
String cleanTranslation(String raw) => raw.replaceAll(_thinkBlock, '').trim();
