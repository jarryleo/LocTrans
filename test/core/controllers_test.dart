import 'package:flutter_test/flutter_test.dart';
import 'package:llamadart/llamadart.dart';
import 'package:loctrans/core/chat_controller.dart';
import 'package:loctrans/core/chat_history.dart';
import 'package:loctrans/core/languages.dart';
import 'package:loctrans/core/model_service.dart';
import 'package:loctrans/core/translate_controller.dart';

import '../support/fakes.dart';

void main() {
  final source = testSpec.source;

  late FakeEngine engine;
  late FakeDownloadManager manager;
  late ModelService model;

  setUp(() {
    engine = FakeEngine();
    manager = FakeDownloadManager();
    model = ModelService(engine: engine, spec: testSpec, downloadManager: manager);
  });

  /// Downloads the model, as the user would before using either page.
  Future<void> downloaded() async {
    manager.entry = FakeDownloadManager.entryFor(source);
    await model.init();
  }

  group('TranslateController', () {
    late TranslateController translate;

    setUp(() => translate = TranslateController(model));

    test('ignores blank text', () async {
      await downloaded();
      await translate.translate('   \n ', TargetLanguage.chinese);
      expect(translate.isTranslating, isFalse);
      expect(engine.loads, 0);
    });

    test('loads the model, streams the translation and cleans it up', () async {
      await downloaded();
      final streamed = <String>[];
      translate.addListener(() => streamed.add(translate.text));

      final job = translate.translate('  Hello  ', TargetLanguage.chinese);
      expect(translate.isTranslating, isTrue);

      await pumpEventQueue();
      expect(engine.loads, 1);
      engine.emit('<think>翻译它</think>');
      await pumpEventQueue();
      engine.emit(' 你好。\n');
      await pumpEventQueue();

      expect(translate.text, contains('你好。'));
      engine.finish();
      await job;

      expect(translate.text, '你好。');
      expect(translate.error, isNull);
      expect(translate.truncated, isFalse);
      expect(translate.target?.language, TargetLanguage.chinese);
      expect(translate.isTranslating, isFalse);
      // The source was trimmed before it was sent.
      expect(engine.request!.last.content, 'Hello');
      expect(streamed, contains('你好。'));
    });

    test('sends Chinese to English when Chinese is selected', () async {
      await downloaded();
      final job = translate.translate('你好', TargetLanguage.chinese);
      await pumpEventQueue();

      expect(translate.target?.autoSwitched, isTrue);
      expect(engine.request!.first.content, contains('English'));
      engine.finish();
      await job;
    });

    test('asks for a dictionary entry when the input is one word', () async {
      await downloaded();
      final job = translate.translate('Hello', TargetLanguage.chinese);
      await pumpEventQueue();

      expect(translate.wordEntry, isTrue);
      expect(engine.request!.first.content, contains('dictionary'));
      expect(engine.request!.first.content, contains('例：'));
      // The example turn comes before the user's own word.
      expect(engine.request!.map((message) => message.role.name), [
        'system',
        'user',
        'assistant',
        'user',
      ]);
      // An English word is shown an English sample.
      expect(engine.request![1].content, 'book');
      expect(engine.request!.last.content, 'Hello');

      engine.emit('Hello /ˈheləʊ/\n\nint.\n1. 你好\n例：Hello!\n译：你好！');
      engine.finish();
      await job;

      expect(translate.text, contains('Hello /ˈheləʊ/'));
      expect(translate.wordEntry, isTrue);
    });

    test('translates a sentence with the plain translator prompt', () async {
      await downloaded();
      final job = translate.translate('Hello there', TargetLanguage.chinese);
      await pumpEventQueue();

      expect(translate.wordEntry, isFalse);
      expect(engine.request!.first.content, contains('Output only the translation'));
      engine.finish();
      await job;
    });

    test('marks a translation cut off at the token limit', () async {
      await downloaded();
      final job = translate.translate('Hello', TargetLanguage.chinese);
      await pumpEventQueue();
      engine.emit('你');
      engine.finish(atLimit: true);
      await job;

      expect(translate.truncated, isTrue);
    });

    test('reports a failed translation', () async {
      await downloaded();
      engine.generationError = LlamaInferenceException('decoder stopped');
      final job = translate.translate('Hello', TargetLanguage.chinese);
      await pumpEventQueue();
      await job;

      expect(translate.error, 'decoder stopped');
      expect(translate.text, isEmpty);
      expect(translate.isTranslating, isFalse);
    });

    test('stopping keeps the translation produced so far', () async {
      await downloaded();
      final job = translate.translate('Hello', TargetLanguage.chinese);
      await pumpEventQueue();
      engine.emit('一部');

      translate.stop();
      engine.finish();
      await job;

      expect(translate.text, '一部');
      expect(translate.error, isNull);
    });

    test('stopping before any text is not a failure', () async {
      await downloaded();
      final job = translate.translate('Hello', TargetLanguage.chinese);
      await pumpEventQueue();

      translate.stop();
      engine.finish();
      await job;

      expect(translate.text, isEmpty);
      expect(translate.error, isNull);
    });

    test('without a model it says nothing, since the banner does', () async {
      await model.init();
      await translate.translate('Hello', TargetLanguage.chinese);

      expect(translate.error, isNull);
      expect(translate.text, isEmpty);
      expect(translate.isTranslating, isFalse);
    });

    test('a load failure is reported with the model\'s own message', () async {
      await downloaded();
      engine.loadError = LlamaModelException('bad file');
      await translate.translate('Hello', TargetLanguage.chinese);

      expect(translate.error, 'bad file');
      expect(engine.request, isNull);
    });
  });

  group('ChatController', () {
    late ChatController chat;

    setUp(() => chat = ChatController(model));

    test('shows the question at once and streams the reply after it', () async {
      await downloaded();
      final job = chat.send('  你好  ');

      expect(chat.isGenerating, isTrue);
      expect(chat.messages.map((message) => message.text), ['你好', '']);
      expect(chat.streamingMessage, isNull);

      await pumpEventQueue();
      expect(engine.loads, 1);
      // The prompt asks for the reply, so it ends with the question.
      expect(engine.request!.map((message) => message.role.name), ['system', 'user']);

      engine.emit('你');
      expect(chat.streamingMessage, chat.messages.last);
      engine.emit('好！');
      engine.finish();
      await job;

      expect(chat.messages.map((message) => message.role), [ChatRole.user, ChatRole.assistant]);
      expect(chat.messages.last.text, '你好！');
      expect(chat.messages.last.failed, isFalse);
      expect(chat.streamingMessage, isNull);
      expect(chat.isGenerating, isFalse);
    });

    test('sends the earlier turns with each new question', () async {
      await downloaded();
      var job = chat.send('一');
      await pumpEventQueue();
      engine.emit('1');
      engine.finish();
      await job;

      job = chat.send('二');
      await pumpEventQueue();
      expect(engine.request!.map((message) => message.role.name), [
        'system',
        'user',
        'assistant',
        'user',
      ]);
      engine.finish();
      await job;
    });

    test('marks a failed reply and leaves it out of the next prompt', () async {
      await downloaded();
      engine.generationError = LlamaInferenceException('decoder stopped');
      var job = chat.send('一');
      await pumpEventQueue();
      await job;

      final failed = chat.messages.last;
      expect(failed.failed, isTrue);
      expect(failed.text, 'decoder stopped');

      engine.generationError = null;
      job = chat.send('二');
      await pumpEventQueue();
      expect(engine.request!.map((message) => message.role.name), ['system', 'user']);
      engine.finish();
      await job;
    });

    test('reports a reply that came back empty', () async {
      await downloaded();
      final job = chat.send('你好');
      await pumpEventQueue();
      engine.finish();
      await job;

      expect(chat.messages.last.failed, isTrue);
      expect(chat.messages.last.failure, ChatFailure.emptyReply);
      expect(chat.messages.last.text, isEmpty);
    });

    test('stopping before any text drops the turn, question included', () async {
      await downloaded();
      var job = chat.send('你好');
      await pumpEventQueue();

      chat.stop();
      engine.finish();
      await job;

      expect(chat.messages, isEmpty);

      job = chat.send('再见');
      await pumpEventQueue();
      expect(engine.request!.map((message) => message.role.name), ['system', 'user']);
      engine.finish();
      await job;
    });

    test('stopping later keeps the partial reply', () async {
      await downloaded();
      final job = chat.send('讲个长一点的故事');
      await pumpEventQueue();
      engine.emit('从前');

      chat.stop();
      engine.finish();
      await job;

      expect(chat.messages.last.text, '从前');
      expect(chat.messages.last.failed, isFalse);
    });

    test('a turn that could not be answered is not sent again', () async {
      // Nothing was downloaded, so the reply can only report that.
      await model.init();
      await chat.send('你好');
      expect(chat.messages.last.failed, isTrue);
      expect(chat.messages.last.failure, ChatFailure.modelNotReady);

      await downloaded();
      final job = chat.send('再见');
      await pumpEventQueue();
      expect(engine.request!.map((message) => message.role.name), ['system', 'user']);
      engine.finish();
      await job;
    });

    test('starts over on request, but not while a reply is streaming', () async {
      await downloaded();
      final job = chat.send('你好');
      await pumpEventQueue();
      chat.clear();
      expect(chat.messages, hasLength(2));

      engine.finish();
      await job;
      chat.clear();
      expect(chat.messages, isEmpty);
    });
  });
}
