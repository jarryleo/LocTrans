import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// One meaning of a dictionary entry, with its bilingual example.
class DictionarySense {
  const DictionarySense({
    required this.number,
    required this.gloss,
    this.example,
    this.exampleTranslation,
  });

  /// The number the entry gives this meaning, kept as the model wrote it.
  final String number;

  /// The meaning in the target language, usually a few near-synonyms.
  final String gloss;

  /// A sentence using the word in this meaning, as the model wrote it.
  final String? example;

  /// The same sentence in the target language.
  final String? exampleTranslation;
}

/// One part-of-speech block of a dictionary entry.
class DictionarySection {
  const DictionarySection({required this.partOfSpeech, required this.senses});

  /// The abbreviation the model used, such as `n.` or `phr.`, or empty.
  final String partOfSpeech;

  final List<DictionarySense> senses;
}

/// A dictionary entry the model wrote, read back into its parts.
class DictionaryEntry {
  const DictionaryEntry({
    required this.headword,
    this.pronunciation,
    required this.sections,
  });

  final String headword;

  /// The pronunciation as the model wrote it, slashes included.
  final String? pronunciation;

  final List<DictionarySection> sections;
}

/// Reads the layout the word-entry prompt asks for back into its parts.
///
/// Returns null when the text is not a dictionary entry — a plain translation,
/// or an entry shaped differently than asked — so the caller can show the text
/// as it is instead of guessing.
DictionaryEntry? parseDictionaryEntry(String text) {
  final lines = text.split('\n');

  var headerAt = -1;
  for (var index = 0; index < lines.length; index++) {
    if (_clean(lines[index]).isNotEmpty) {
      headerAt = index;
      break;
    }
  }
  if (headerAt < 0) return null;

  final header = _clean(lines[headerAt]);
  final pronunciation = _pronunciation.firstMatch(header);
  final headword =
      (pronunciation == null
              ? header
              : header.substring(0, pronunciation.start))
          .trim();
  if (headword.isEmpty) return null;

  final sections = <_SectionBuilder>[];
  _SectionBuilder? section;
  _SenseBuilder? sense;
  _Field field = _Field.none;

  for (final raw in lines.skip(headerAt + 1)) {
    final line = _clean(raw);
    if (line.isEmpty) {
      sense = null;
      field = _Field.none;
      continue;
    }

    final partOfSpeech = _posLine.firstMatch(
      line.replaceAll(_brackets, '').trim(),
    );
    if (partOfSpeech != null) {
      section = _startSection(sections, _canonicalPos(partOfSpeech.group(1)!));
      sense = null;
      field = _Field.none;
      continue;
    }

    final numbered = _senseLine.firstMatch(line);
    if (numbered != null) {
      var gloss = numbered.group(2)!.trim();
      // A model may keep the part of speech on the meaning line as well.
      final inline = _inlinePos.firstMatch(gloss);
      if (inline != null) {
        final name = _canonicalPos(inline.group(1)!);
        if (section == null || section.partOfSpeech != name) {
          section = _startSection(sections, name);
        }
        gloss = inline.group(2)!.trim();
      } else {
        section ??= _startSection(sections, '');
      }
      sense = _SenseBuilder(numbered.group(1)!, gloss);
      section.senses.add(sense);
      field = _Field.gloss;
      continue;
    }

    final example = _exampleLine.firstMatch(line);
    if (example != null && sense != null) {
      final body = example.group(1)!.trim();
      // Some models put the pair on one line, divided by a dash.
      final divided = _dividedExample.firstMatch(body);
      if (divided != null) {
        sense.example = divided.group(1)!.trim();
        sense.exampleTranslation = divided.group(2)!.trim();
        field = _Field.none;
      } else {
        sense.example = body;
        field = _Field.example;
      }
      continue;
    }

    final translation = _translationLine.firstMatch(line);
    if (translation != null && sense != null) {
      sense.exampleTranslation = translation.group(1)!.trim();
      field = _Field.translation;
      continue;
    }

    // A line the model wrapped: continue whatever the previous line started.
    if (sense != null) {
      switch (field) {
        case _Field.gloss:
          sense.gloss = _join(sense.gloss, line);
        case _Field.example:
          sense.example = _join(sense.example ?? '', line);
        case _Field.translation:
          sense.exampleTranslation = _join(
            sense.exampleTranslation ?? '',
            line,
          );
        case _Field.none:
          break;
      }
    }
  }

  // A model may repeat a part of speech in a second block; show it once.
  final merged = <_SectionBuilder>[];
  for (final builder in sections) {
    if (builder.senses.isEmpty) continue;
    final at = builder.partOfSpeech.isEmpty
        ? -1
        : merged.indexWhere((section) => section.partOfSpeech == builder.partOfSpeech);
    if (at >= 0) {
      merged[at].senses.addAll(builder.senses);
    } else {
      merged.add(builder);
    }
  }

  final built = <DictionarySection>[
    for (final builder in merged)
      DictionarySection(
        partOfSpeech: builder.partOfSpeech,
        senses: [
          for (final sense in builder.senses)
            DictionarySense(
              number: sense.number,
              gloss: sense.gloss,
              example: sense.example,
              exampleTranslation: sense.exampleTranslation,
            ),
        ],
      ),
  ];
  if (built.isEmpty) return null;

  return DictionaryEntry(
    headword: headword,
    pronunciation: pronunciation?.group(0)?.trim(),
    sections: built,
  );
}

/// A dictionary entry, laid out the way a printed one reads.
class DictionaryText extends StatelessWidget {
  const DictionaryText({super.key, required this.entry});

  final DictionaryEntry entry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pronunciation = entry.pronunciation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 2,
          children: [
            Text(
              entry.headword,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                height: 1.3,
                color: scheme.onSurface,
              ),
            ),
            if (pronunciation != null)
              Text(
                pronunciation,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.3,
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        for (final section in entry.sections) ...[
          const SizedBox(height: 16),
          _SectionView(section: section),
        ],
      ],
    );
  }
}

class _SectionView extends StatelessWidget {
  const _SectionView({required this.section});

  final DictionarySection section;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (section.partOfSpeech.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              section.partOfSpeech,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: scheme.primary,
              ),
            ),
          ),
        for (final sense in section.senses) _SenseView(sense: sense),
      ],
    );
  }
}

class _SenseView extends StatelessWidget {
  const _SenseView({required this.sense});

  final DictionarySense sense;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final example = sense.example;
    final exampleTranslation = sense.exampleTranslation;
    final muted = TextStyle(
      fontSize: 13.5,
      height: 1.55,
      color: scheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                child: Text(
                  '${sense.number}.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.55,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  sense.gloss,
                  style: TextStyle(
                    fontSize: 15.5,
                    height: 1.55,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          if (example != null || exampleTranslation != null)
            Padding(
              padding: const EdgeInsets.only(left: 24, top: 5),
              child: Container(
                padding: const EdgeInsets.only(left: 10),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: scheme.primary.withValues(alpha: 0.22),
                      width: 2,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (example != null)
                      _ExampleLine(
                        label: l10n.dictionaryExample,
                        text: example,
                        style: muted,
                      ),
                    if (exampleTranslation != null)
                      _ExampleLine(
                        label: l10n.dictionaryTranslation,
                        text: exampleTranslation,
                        style: muted.copyWith(
                          color: scheme.onSurfaceVariant.withValues(
                            alpha: 0.78,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExampleLine extends StatelessWidget {
  const _ExampleLine({
    required this.label,
    required this.text,
    required this.style,
  });

  final String label;
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 36,
          child: Text(label, style: style.copyWith(fontSize: 12.5)),
        ),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

class _SectionBuilder {
  _SectionBuilder(this.partOfSpeech);

  final String partOfSpeech;
  final List<_SenseBuilder> senses = [];
}

class _SenseBuilder {
  _SenseBuilder(this.number, this.gloss);

  final String number;
  String gloss;
  String? example;
  String? exampleTranslation;
}

_SectionBuilder _startSection(
  List<_SectionBuilder> sections,
  String partOfSpeech,
) {
  final section = _SectionBuilder(partOfSpeech);
  sections.add(section);
  return section;
}

enum _Field { none, gloss, example, translation }

/// Strips the marks a model adds around the layout: bold asterisks, list
/// bullets and surrounding space.
String _clean(String line) =>
    line.replaceAll('*', '').replaceAll(_bullet, '').trim();

final RegExp _bullet = RegExp(r'^[-•·]\s+');

/// The pronunciation the headword line carries, in slashes or brackets.
final RegExp _pronunciation = RegExp(r'([/\[（(])([^/\]）)]{1,40})([/\]）)])');

/// A line holding nothing but a part of speech, such as `n.` or `[n.]`.
final RegExp _posLine = RegExp(
  r'^(n|vt|vi|v|adj|adv|prep|conj|pron|num|art|int|interj|aux|det|phr|abbr|pl|名词|动词|形容词|副词|介词|连词|代词|数词|冠词|感叹词|短语)\.?$',
  caseSensitive: false,
);

/// Brackets a model may wrap a part of speech in.
final RegExp _brackets = RegExp(r'[\[\]【】]');

/// A numbered meaning: `1. gloss`, `1、gloss` or `1）gloss`.
final RegExp _senseLine = RegExp(r'^(\d{1,2})\s*[.、)）．]\s*(.*)$');

/// A part of speech the model kept on the meaning line, such as `[n.]`.
final RegExp _inlinePos = RegExp(r'^[\[【]\s*([^\]】\s]{1,10})\s*[\]】]\s*(.*)$');

/// An example sentence, labelled `例：` / `例句：` (or English labels).
final RegExp _exampleLine = RegExp(
  r'^(?:例[句]?|Ex(?:ample)?)\s*[：:]\s*(.*)$',
  caseSensitive: false,
);

/// The translation of the example, labelled `译：` / `译文：`.
final RegExp _translationLine = RegExp(
  r'^(?:译[文句]?|翻译|Trans(?:lation)?)\s*[：:]\s*(.*)$',
  caseSensitive: false,
);

/// A pair written on one line as `<sentence> —— <translation>`.
final RegExp _dividedExample = RegExp(r'^(.+?)\s*—{1,2}\s*(.+)$');

const Set<String> _chinesePos = {
  '名词',
  '动词',
  '形容词',
  '副词',
  '介词',
  '连词',
  '代词',
  '数词',
  '冠词',
  '感叹词',
  '短语',
};

/// Adds the dot a written abbreviation carries, and leaves Chinese labels be.
String _canonicalPos(String raw) {
  final name = raw
      .trim()
      .replaceAll('.', '')
      .replaceAll(']', '')
      .replaceAll('】', '')
      .trim();
  if (_chinesePos.contains(name)) return name;
  return '${name.toLowerCase()}.';
}

final RegExp _cjk = RegExp(
  r'[\u3000-\u303F\u3040-\u30FF\u3400-\u4DBF\u4E00-\u9FFF\uAC00-\uD7AF\uF900-\uFAFF\uFF00-\uFFEF]',
);

/// Joins a wrapped line to the line it continues, spacing it only when neither
/// side is written in a script that needs no spaces.
String _join(String kept, String added) {
  if (kept.isEmpty) return added;
  if (_cjk.hasMatch(kept[kept.length - 1]) || _cjk.hasMatch(added[0])) {
    return '$kept$added';
  }
  return '$kept $added';
}
