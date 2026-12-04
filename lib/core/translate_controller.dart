import 'package:llamadart/llamadart.dart';
import 'package:flutter/foundation.dart';

import 'languages.dart';
import 'model_service.dart';
import 'throttled_notifications.dart';
import 'translator.dart';

/// State of the translate page: the text being produced and its status.
class TranslateController extends ChangeNotifier with ThrottledNotifications {
  TranslateController(this._model);

  final ModelService _model;

  final StringBuffer _pending = StringBuffer();
  Future<void>? _job;
  bool _stopRequested = false;

  /// The finished translation.
  String _translation = '';

  /// Why the last translation failed.
  String? error;

  /// Whether the last translation was cut off at the token limit.
  bool truncated = false;

  /// Where the last translation went, once a direction has been resolved.
  TranslationTarget? target;

  /// Whether the last request was a dictionary entry for a single word.
  bool _wordEntry = false;

  /// Whether the text on screen is a dictionary entry rather than a plain
  /// translation, so the page can label and lay it out differently.
  bool get wordEntry => _wordEntry;

  /// Whether a translation is running, including the model load before it.
  bool get isTranslating => _job != null;

  /// The translation so far, while it is streaming and after it is done.
  String get text => _pending.isEmpty ? _translation : _translation + _pending.toString();

  /// Translates [text], or returns at once if it is blank or something is
  /// already running.
  Future<void> translate(String text, TargetLanguage selected) {
    final source = text.trim();
    if (source.isEmpty || _job != null || _model.isGenerating) {
      return Future.value();
    }
    return _job = _translate(source, selected).whenComplete(() {
      _job = null;
      // The translation is complete: drop its streaming cursor.
      notifyNow();
    });
  }

  /// Stops the running translation and keeps what has been produced so far.
  void stop() {
    _stopRequested = true;
    _model.stop();
  }

  Future<void> _translate(String source, TargetLanguage selected) async {
    final target = resolveTarget(source, selected);
    this.target = target;
    // One word gets a dictionary entry; anything longer is translated as text.
    _wordEntry = looksLikeWord(source);
    _stopRequested = false;
    _translation = '';
    _pending.clear();
    error = null;
    truncated = false;
    notifyNow();

    if (!await _model.ensureLoaded()) {
      // The banner says why the model could not be loaded.
      error = _model.errorMessage;
      notifyNow();
      return;
    }

    try {
      final result = await _model.generate(
        _wordEntry
            ? wordEntryMessages(source, target.language)
            : translationMessages(source, target.language),
        params: _wordEntry ? wordEntryParams : translationParams,
        onDelta: (delta) {
          _pending.write(delta);
          notifyThrottled();
        },
      );
      _pending.clear();
      _translation = cleanTranslation(result.text);
      truncated = result.truncated;
    } on LlamaException catch (exception) {
      _pending.clear();
      // Stopping before any text arrives is a cancelled turn, not a failure.
      if (!_stopRequested) error = exception.message;
    }
    notifyNow();
  }
}
