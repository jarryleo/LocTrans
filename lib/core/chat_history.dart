import 'package:llamadart/llamadart.dart';

enum ChatRole { user, assistant }

/// One message of the conversation shown on the chat page.
class ChatMessage {
  ChatMessage({required this.role, this.text = '', this.failed = false});

  final ChatRole role;
  String text;

  /// Whether this reply reports a failure instead of model output. A failed
  /// reply, and the question it answers, are left out of later prompts.
  bool failed;
}

const String chatSystemPrompt =
    '你是 LocTrans 的聊天助手，一个运行在用户设备上的本地小型语言模型。'
    '回答要简洁、友好、准确，并使用与用户相同的语言。';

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
