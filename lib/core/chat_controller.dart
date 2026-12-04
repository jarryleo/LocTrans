import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart';

import 'chat_history.dart';
import 'model_service.dart';
import 'throttled_notifications.dart';

/// State of the chat page: the conversation and its streaming reply.
class ChatController extends ChangeNotifier with ThrottledNotifications {
  ChatController(this._model);

  final ModelService _model;

  /// The conversation, oldest first.
  final List<ChatMessage> messages = [];

  final StringBuffer _reply = StringBuffer();
  Future<void>? _job;
  bool _stopRequested = false;

  /// The reply being streamed, while one is.
  ChatMessage? _activeReply;

  /// Whether a reply is being produced, including the model load before it.
  bool get isGenerating => _job != null;

  /// The message currently being streamed into, or null.
  ChatMessage? get streamingMessage => _activeReply;

  /// Sends [text] and streams the reply. Returns at once if the text is blank
  /// or something is already running.
  Future<void> send(String text) {
    final source = text.trim();
    if (source.isEmpty || _job != null || _model.isGenerating) {
      return Future.value();
    }
    return _job = _send(source).whenComplete(() {
      _job = null;
      // The last reply is complete: drop its streaming cursor.
      notifyNow();
    });
  }

  /// Stops the running reply and keeps what has been produced so far.
  void stop() {
    _stopRequested = true;
    _model.stop();
  }

  /// Starts a new conversation. It does nothing while a reply is streaming.
  void clear() {
    if (_job != null) return;
    messages.clear();
    notifyNow();
  }

  Future<void> _send(String source) async {
    final question = ChatMessage(role: ChatRole.user, text: source);
    final reply = ChatMessage(role: ChatRole.assistant);
    messages.add(question);
    // The prompt leaves the reply out: it is what the model is asked for.
    final history = buildChatHistory(messages, systemPrompt: chatSystemPrompt);
    messages.add(reply);
    _reply.clear();
    _stopRequested = false;
    notifyNow();

    if (!await _model.ensureLoaded()) {
      reply.failed = true;
      final message = _model.errorMessage;
      if (message == null || message.isEmpty) {
        // No model to ask: the page says why, in the interface language.
        reply.failure = ChatFailure.modelNotReady;
      } else {
        // A load failure keeps the backend's own description.
        reply.text = message;
      }
      notifyNow();
      return;
    }

    try {
      _activeReply = reply;
      final result = await _model.generate(
        history,
        params: chatParams,
        onDelta: (delta) {
          _reply.write(delta);
          reply.text = _reply.toString();
          notifyThrottled();
        },
      );
      reply.text = result.text.trim();
    } on LlamaException catch (exception) {
      if (!_stopRequested) {
        reply
          ..failed = true
          ..text = exception.message;
      }
    } finally {
      _activeReply = null;
    }
    if (reply.text.isEmpty && !reply.failed) {
      if (_stopRequested) {
        // Stopped before any text arrived: drop the turn, question included,
        // so the conversation has no unanswered message.
        messages
          ..remove(reply)
          ..removeWhere((message) => identical(message, question));
      } else {
        reply
          ..failed = true
          ..failure = ChatFailure.emptyReply
          ..text = '';
      }
    }
    notifyNow();
  }
}
