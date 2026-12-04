import 'package:llamadart/llamadart.dart';

enum ChatRole { user, assistant }

/// Why a reply reports a failure instead of model output.
enum ChatFailure {
  /// The reply holds model output or a backend error message.
  none,

  /// No model was loaded, so the request never reached one.
  modelNotReady,

  /// The model finished without producing any text.
  emptyReply,
}

/// One message of the conversation shown on the chat page.
class ChatMessage {
  ChatMessage({
    required this.role,
    this.text = '',
    this.failed = false,
    this.failure = ChatFailure.none,
  });

  final ChatRole role;
  String text;

  /// Whether this reply reports a failure instead of model output. A failed
  /// reply, and the question it answers, are left out of later prompts.
  bool failed;

  /// Why the reply failed, so the page can say it in the interface language.
  /// [ChatFailure.none] means [text] itself is shown.
  ChatFailure failure;
}

/// The assistant's role. Written in English so the model answers in whatever
/// language the user writes, rather than being biased towards Chinese by the
/// prompt itself.
const String chatSystemPrompt =
    "You are LocTrans's chat assistant, a small local language model running on "
    'the user\'s device. Answer concisely, friendly and accurately, and use the '
    'same language as the user.';

const GenerationParams chatParams = GenerationParams(
  maxTokens: 768,
  temp: 0.7,
  topP: 0.9,
  topK: 40,
  penalty: 1.1,
);

/// How much of the earlier conversation is sent with each reply.
const int maxHistoryMessages = 16;
const int maxHistoryCharacters = 6000;

/// Builds the prompt for the next reply from [messages], which must not
/// include the reply being generated.
///
/// The newest messages are kept first. The newest one always survives the
/// size limits, since it is what the model is asked to answer.
List<LlamaChatMessage> buildChatHistory(
  Iterable<ChatMessage> messages, {
  required String systemPrompt,
  int maxMessages = maxHistoryMessages,
  int maxCharacters = maxHistoryCharacters,
}) {
  final kept = <ChatMessage>[];
  var characters = 0;
  for (final message in _withoutFailedTurns(messages).reversed) {
    if (kept.length >= maxMessages) break;
    characters += message.text.length;
    if (kept.isNotEmpty && characters > maxCharacters) break;
    kept.add(message);
  }
  // A reply needs the question before it.
  while (kept.isNotEmpty && kept.last.role == ChatRole.assistant) {
    kept.removeLast();
  }
  return [
    LlamaChatMessage.fromText(role: LlamaChatRole.system, text: systemPrompt),
    for (final message in kept.reversed)
      LlamaChatMessage.fromText(
        role: message.role == ChatRole.user ? LlamaChatRole.user : LlamaChatRole.assistant,
        text: message.text,
      ),
  ];
}

/// Drops failed replies together with the questions they were answering.
List<ChatMessage> _withoutFailedTurns(Iterable<ChatMessage> messages) {
  final usable = <ChatMessage>[];
  final list = messages.toList();
  for (var index = 0; index < list.length; index++) {
    final message = list[index];
    if (message.failed) continue;
    final next = index + 1 < list.length ? list[index + 1] : null;
    final answeredWithFailure =
        next != null && next.role == ChatRole.assistant && next.failed;
    if (message.role == ChatRole.user && answeredWithFailure) continue;
    usable.add(message);
  }
  return usable;
}
