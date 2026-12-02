import 'package:flutter_test/flutter_test.dart';
import 'package:llamadart/llamadart.dart';
import 'package:loctrans/core/chat_history.dart';

ChatMessage user(String text) => ChatMessage(role: ChatRole.user, text: text);
ChatMessage assistant(String text, {bool failed = false}) =>
    ChatMessage(role: ChatRole.assistant, text: text, failed: failed);

List<String> roles(List<LlamaChatMessage> messages) => [
  for (final message in messages) message.role.name,
];

void main() {
  const prompt = 'system prompt';

  group('buildChatHistory', () {
    test('sends the system prompt alone before the first message', () {
      final history = buildChatHistory([], systemPrompt: prompt);
      expect(history, hasLength(1));
      expect(history.single.role, LlamaChatRole.system);
      expect(history.single.content, prompt);
    });

    test('keeps the turns in order with their roles', () {
      final history = buildChatHistory(
        [user('你好'), assistant('你好！'), user('再见')],
        systemPrompt: prompt,
      );
      expect(roles(history), ['system', 'user', 'assistant', 'user']);
      expect(history[2].content, '你好！');
    });
  });

  group('failed turns', () {
    test('leaves out a failed reply and the question it answers', () {
      final history = buildChatHistory(
        [user('一'), assistant('好的'), user('二'), assistant('boom', failed: true), user('三')],
        systemPrompt: prompt,
      );
      expect(roles(history), ['system', 'user', 'assistant', 'user']);
      expect(history.last.content, '三');
    });

    test('does not start with a stray question', () {
      // A question whose reply failed is dropped before any trimming.
      final history = buildChatHistory(
        [user('坏问题'), assistant('bad', failed: true)],
        systemPrompt: prompt,
      );
      expect(roles(history), ['system']);
    });
  });

  group('trimming', () {
    test('drops the oldest turns past the character budget', () {
      final history = buildChatHistory(
        [
          user('a' * 60),
          assistant('b' * 60),
          user('c' * 60),
          assistant('d' * 60),
          user('最近的问题'),
        ],
        systemPrompt: prompt,
        maxCharacters: 130,
      );
      // Newest first: 5 + 60 = 65 fits, the next 60 would reach 125, the one
      // after 185 does not.
      expect(roles(history), ['system', 'user', 'assistant', 'user']);
      expect(history[1].content, 'c' * 60);
    });

    test('keeps the newest message even when it is over the budget', () {
      final history = buildChatHistory(
        [user('short'), user('x' * 500)],
        systemPrompt: prompt,
        maxCharacters: 100,
      );
      expect(roles(history), ['system', 'user']);
      expect(history.last.content, 'x' * 500);
    });

    test('limits the number of messages', () {
      final turns = [
        for (var turn = 0; turn < 10; turn++) ...[
          user('q$turn'),
          assistant('a$turn'),
        ],
      ];
      final history = buildChatHistory(
        turns,
        systemPrompt: prompt,
        maxMessages: 4,
      );
      expect(roles(history), ['system', 'user', 'assistant', 'user', 'assistant']);
      expect(history.last.content, 'a9');
    });

    test('never starts with a reply', () {
      final history = buildChatHistory(
        [user('q1'), assistant('a1'), user('q2'), assistant('a2')],
        systemPrompt: prompt,
        maxMessages: 3,
      );
      // The three newest are a2, q2 and a1; a1 would be a reply with nothing
      // before it, so it goes.
      expect(roles(history), ['system', 'user', 'assistant']);
      expect(history[1].content, 'q2');
    });
  });
}
