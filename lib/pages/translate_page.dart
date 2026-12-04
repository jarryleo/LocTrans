import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_services.dart';
import '../core/model_service.dart';
import '../core/settings_controller.dart';
import '../core/translate_controller.dart';
import '../core/translator.dart';
import '../widgets/dictionary_text.dart';
import '../widgets/language_menu.dart';
import '../widgets/model_banner.dart';
import '../widgets/page_frame.dart';
import '../widgets/streaming_text.dart';
import '../widgets/thinking_dots.dart';

/// The home page: text in on top, the translation out below.
class TranslatePage extends StatefulWidget {
  const TranslatePage({super.key, required this.services});

  final AppServices services;

  @override
  State<TranslatePage> createState() => _TranslatePageState();
}

class _TranslatePageState extends State<TranslatePage> {
  final _input = TextEditingController();

  AppServices get _services => widget.services;

  @override
  void initState() {
    super.initState();
    _changes = Listenable.merge([
      _services.model,
      _services.translate,
      _services.settings,
      _input,
    ]);
  }

  late final Listenable _changes;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _translate() =>
      _services.translate.translate(_input.text, _services.settings.targetLanguage);

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.isEmpty) return;
    _input.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ContentColumn(
      builder: (context, viewportHeight) => ListenableBuilder(
        listenable: _changes,
        builder: (context, _) => _buildContent(context, viewportHeight),
      ),
    );
  }

  Widget _buildContent(BuildContext context, double viewportHeight) {
    final services = _services;
    final model = services.model;
    final translate = services.translate;
    final source = _input.text;
    final hasText = source.trim().isNotEmpty;
    final word = looksLikeWord(source);

    // While translating, show the direction the request resolved. Otherwise
    // preview the direction the current text would take.
    final target = translate.isTranslating
        ? translate.target ?? resolveTarget(source, services.settings.targetLanguage)
        : resolveTarget(source, services.settings.targetLanguage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ModelBanner(model: model, onManage: services.pages.showSettings),
        _SourceCard(
          controller: _input,
          enabled: !translate.isTranslating,
          onPaste: _paste,
          onTranslate: _translate,
        ),
        const SizedBox(height: 8),
        _Controls(
          model: model,
          translate: translate,
          settings: services.settings,
          target: target,
          hasText: hasText,
          word: word,
          onTranslate: _translate,
        ),
        const SizedBox(height: 8),
        _ResultCard(
          translate: translate,
          // Leave the room the rest of the page needs, so the translation
          // fills a tall window without pushing anything off a short one.
          minHeight: (viewportHeight - 460).clamp(180.0, 520.0),
        ),
        const SizedBox(height: 14),
        _ModelFootnote(model: model),
      ],
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({
    required this.controller,
    required this.enabled,
    required this.onPaste,
    required this.onTranslate,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onPaste;
  final VoidCallback onTranslate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
      color: scheme.onSurfaceVariant,
    );
    final action = TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 10),
    );
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
            child: Row(
              children: [
                Icon(Icons.edit_outlined, size: 16, color: scheme.primary),
                const SizedBox(width: 8),
                Text('原文', style: label),
                const Spacer(),
                TextButton.icon(
                  onPressed: enabled ? onPaste : null,
                  style: action,
                  icon: Icon(Icons.content_paste_rounded, size: 16, color: scheme.onSurfaceVariant),
                  label: const Text('粘贴'),
                ),
                TextButton.icon(
                  onPressed: enabled && controller.text.isNotEmpty ? controller.clear : null,
                  style: action,
                  icon: Icon(Icons.delete_outline_rounded, size: 16, color: scheme.onSurfaceVariant),
                  label: const Text('清空'),
                ),
              ],
            ),
          ),
          CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.enter, control: true): onTranslate,
              const SingleActivator(LogicalKeyboardKey.enter, meta: true): onTranslate,
            },
            child: TextField(
              controller: controller,
              enabled: enabled,
              minLines: 5,
              maxLines: 12,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              style: TextStyle(fontSize: 16.5, height: 1.55, color: scheme.onSurface),
              decoration: InputDecoration(
                hintText: '输入要翻译的文本…',
                hintStyle: TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.6)),
                isDense: true,
                contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The language menu on the left and the translate button on the right.
class _Controls extends StatelessWidget {
  const _Controls({
    required this.model,
    required this.translate,
    required this.settings,
    required this.target,
    required this.hasText,
    required this.word,
    required this.onTranslate,
  });

  final ModelService model;
  final TranslateController translate;
  final SettingsController settings;
  final TranslationTarget target;
  final bool hasText;

  /// Whether the input reads as one word, so a dictionary entry is on offer.
  final bool word;
  final VoidCallback onTranslate;

  /// Height of the controls band. The language menu and button sit centred
  /// inside it, so they stay centred between the two cards no matter whether
  /// the hint line below them is showing.
  static const double _bandHeight = 96;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hint = _hint();
    return SizedBox(
      height: _bandHeight,
      child: Stack(
        children: [
          Positioned.fill(
            child: Center(
              child: Row(
                children: [
                  LanguageMenu(
                    value: settings.targetLanguage,
                    onChanged: (language) => settings.targetLanguage = language,
                  ),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.94, end: 1).animate(animation),
                        child: child,
                      ),
                    ),
                    child: _button(),
                  ),
                ],
              ),
            ),
          ),
          // Pinned to the bottom of the band so appearing and disappearing
          // never shifts the row off centre.
          if (hint != null)
            Positioned(
              left: 4,
              right: 4,
              bottom: 0,
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 15, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      hint,
                      style: TextStyle(fontSize: 12.5, height: 1.4, color: scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _button() {
    if (translate.isTranslating) {
      if (model.phase == ModelPhase.loading) {
        return FilledButton.icon(
          key: const ValueKey('loading'),
          onPressed: null,
          icon: const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          label: const Text('加载模型中…'),
        );
      }
      return OutlinedButton.icon(
        key: const ValueKey('stop'),
        onPressed: translate.stop,
        icon: const Icon(Icons.stop_rounded, size: 18),
        label: const Text('停止'),
      );
    }
    final enabled = hasText && model.phase.canLoad && !model.isGenerating;
    return FilledButton.icon(
      key: const ValueKey('translate'),
      onPressed: enabled ? onTranslate : null,
      icon: const Icon(Icons.auto_awesome_rounded, size: 18),
      label: const Text('翻译'),
    );
  }

  String? _hint() {
    if (translate.isTranslating && model.phase == ModelPhase.loading) {
      return '首次使用需要把模型加载到内存，请稍候…';
    }
    if (target.autoSwitched) {
      return word && hasText ? '检测到中文，将翻译成英语，并按词典给出释义' : '检测到中文，将翻译成英语';
    }
    if (!translate.isTranslating && hasText && word) {
      return '识别为单个词，将按词典给出读音、词性与双语例句';
    }
    if (!translate.isTranslating && model.isGenerating) return '对话页正在生成回复，请稍候';
    if (!translate.isTranslating && model.phase == ModelPhase.available && hasText) {
      return '首次翻译需要先加载模型，会多等一会儿';
    }
    return null;
  }
}

class _ResultCard extends StatefulWidget {
  const _ResultCard({required this.translate, required this.minHeight});

  final TranslateController translate;
  final double minHeight;

  @override
  State<_ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<_ResultCard> {
  Timer? _copiedTimer;
  bool _copied = false;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.translate.text));
    if (!mounted) return;
    setState(() => _copied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final translate = widget.translate;
    final text = translate.text;
    final streaming = translate.isTranslating && text.isNotEmpty;
    final label = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
      color: scheme.onSurfaceVariant,
    );

    final Widget body;
    final error = translate.error;
    if (error != null) {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, size: 18, color: scheme.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(error, style: TextStyle(fontSize: 14.5, height: 1.5, color: scheme.error)),
          ),
        ],
      );
    } else if (text.isNotEmpty) {
      // A finished dictionary entry is laid out as one; a reply that does not
      // read as an entry falls back to the text as written.
      final entry = !streaming && translate.wordEntry ? parseDictionaryEntry(text) : null;
      body = SelectionArea(
        child: entry != null
            ? DictionaryText(entry: entry)
            : StreamingText(
                text: text,
                active: streaming,
                cursorColor: scheme.primary,
                cursorHeight: 20,
                style: TextStyle(fontSize: 16.5, height: 1.6, color: scheme.onSurface),
              ),
      );
    } else if (translate.isTranslating) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ThinkingDots(),
            const SizedBox(height: 10),
            Text('正在翻译…', style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
          ],
        ),
      );
    } else {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.article_outlined, size: 30, color: scheme.outlineVariant),
            const SizedBox(height: 10),
            Text(
              '译文会显示在这里',
              style: TextStyle(fontSize: 13.5, color: scheme.onSurfaceVariant.withValues(alpha: 0.7)),
            ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 12, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  translate.wordEntry ? Icons.menu_book_outlined : Icons.article_outlined,
                  size: 16,
                  color: scheme.primary,
                ),
                const SizedBox(width: 8),
                Text(translate.wordEntry ? '释义' : '译文', style: label),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: text.isEmpty
                      ? const SizedBox(key: ValueKey('none'))
                      : FilledButton.tonalIcon(
                          key: ValueKey(_copied),
                          onPressed: streaming ? null : _copy,
                          style: FilledButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          icon: Icon(
                            _copied ? Icons.check_rounded : Icons.copy_all_rounded,
                            size: 16,
                          ),
                          label: Text(_copied ? '已复制' : '复制'),
                        ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ConstrainedBox(constraints: BoxConstraints(minHeight: widget.minHeight), child: body),
            if (translate.truncated)
              Padding(
                padding: const EdgeInsets.only(top: 8, left: 2),
                child: Text(
                  '输出达到长度上限，译文可能不完整',
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.tertiary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Where the model stands when everything is fine, with a way to release it.
class _ModelFootnote extends StatelessWidget {
  const _ModelFootnote({required this.model});

  final ModelService model;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final phase = model.phase;
    if (!phase.canLoad) return const SizedBox.shrink();
    final ready = phase == ModelPhase.ready;
    return Row(
      children: [
        Icon(
          ready ? Icons.check_circle_rounded : Icons.download_done_rounded,
          size: 15,
          color: ready ? scheme.primary : scheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            ready
                ? '${model.displayName} 已加载到内存'
                    '${model.usesCpuFallback ? '（显卡显存不足，改用 CPU）' : ''}'
                : '${model.displayName} 已下载，点击翻译时才会加载到内存',
            style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
          ),
        ),
        if (ready)
          TextButton(
            onPressed: model.isGenerating ? null : model.unload,
            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            child: const Text('释放内存'),
          ),
      ],
    );
  }
}
