import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:llamadart/llamadart.dart';
import 'package:loctrans/core/model_service.dart';

import '../support/fakes.dart';

/// Waits until [condition] holds, giving background work time to get there.
Future<void> until(bool Function() condition) async {
  for (var tries = 0; !condition(); tries++) {
    if (tries > 500) fail('The condition was not met in time.');
    await Future<void>.delayed(const Duration(milliseconds: 2));
  }
}

LlamaChatMessage message(String text) =>
    LlamaChatMessage.fromText(role: LlamaChatRole.user, text: text);

const params = GenerationParams(maxTokens: 16);

void main() {
  final source = ModelSource.parse('https://example.com/models/model.gguf');

  late FakeEngine engine;
  late FakeDownloadManager manager;
  late ModelService service;

  /// Creates a service with the model store, or without it as on the web.
  ModelService createService({bool withStore = true}) {
    return ModelService(
      engine: engine,
      source: source,
      downloadManager: withStore ? manager : null,
      sha256: 'a' * 64,
    );
  }

  setUp(() {
    engine = FakeEngine();
    manager = FakeDownloadManager();
    service = createService();
  });

  /// Brings the service to a downloaded model, without loading it.
  Future<void> downloaded() async {
    manager.entry = FakeDownloadManager.entryFor(source);
    await service.init();
  }

  /// Brings the service to a loaded model.
  Future<void> ready() async {
    await downloaded();
    await service.ensureLoaded();
  }

  group('init', () {
    test('reports a missing model when nothing was downloaded', () async {
      await service.init();
      expect(service.phase, ModelPhase.missing);
      expect(service.hasModel, isFalse);
    });

    test('finds a downloaded model without loading it', () async {
      await downloaded();
      expect(service.phase, ModelPhase.available);
      expect(service.hasModel, isTrue);
      expect(engine.loads, 0);
    });
  });

  group('download', () {
    test('reports progress, verifies the file and leaves it unloaded', () async {
      await service.init();
      final progress = <double?>[];
      service.addListener(() => progress.add(service.downloadProgress));
      await service.download();

      expect(service.phase, ModelPhase.available);
      expect(service.hasModel, isTrue);
      expect(service.downloadProgress, 1);
      expect(progress, contains(0.25));
      expect(manager.requestedChecksum, 'a' * 64);
      // Loading waits for the first request.
      expect(engine.loads, 0);
    });

    test('is refused while a model is already downloaded', () async {
      await downloaded();
      await service.download();
      expect(manager.downloads, 0);
    });

    test('a failed download is reported and can be retried', () async {
      await service.init();
      manager.downloadError = LlamaModelException('network down');
      await service.download();

      expect(service.phase, ModelPhase.failed);
      expect(service.errorMessage, 'network down');
      expect(service.hasModel, isFalse);

      manager.downloadError = null;
      await service.retry();
      expect(manager.downloads, 2);
      expect(service.phase, ModelPhase.available);
    });

    test('cancelling is the user\'s choice, so it offers the download again', () async {
      await service.init();
      manager.stepDelay = const Duration(milliseconds: 20);
      final download = service.download();
      await until(() => (service.downloadProgress ?? 0) > 0);
      expect(service.phase, ModelPhase.downloading);

      service.cancelDownload();
      await download;
      expect(service.phase, ModelPhase.missing);
      expect(service.errorMessage, isNull);
    });
  });

  group('loading', () {
    test('does not load a model that was not downloaded', () async {
      await service.init();
      expect(await service.ensureLoaded(), isFalse);
      expect(engine.loads, 0);
    });

    test('shares one load between concurrent requests', () async {
      await downloaded();
      engine.loadGate = Completer<void>();

      final first = service.ensureLoaded();
      expect(service.phase, ModelPhase.loading);
      final second = service.ensureLoaded();
      expect(identical(first, second), isTrue);

      engine.loadGate!.complete();
      expect(await first, isTrue);
      expect(await second, isTrue);
      expect(engine.loads, 1);
      expect(service.phase, ModelPhase.ready);
    });

    test('a failed load is reported and can be retried', () async {
      await downloaded();
      engine.loadError = LlamaModelException('bad file');
      expect(await service.ensureLoaded(), isFalse);

      expect(service.phase, ModelPhase.failed);
      expect(service.errorMessage, 'bad file');
      expect(service.hasModel, isTrue);

      engine.loadError = null;
      await service.retry();
      expect(service.phase, ModelPhase.ready);
    });

    test('a load that cannot be retried says so', () async {
      await service.init();
      await service.retry();
      expect(engine.loads, 0);
      expect(manager.downloads, 1);
    });

    test('releasing puts the model back on disk for the next request', () async {
      await ready();
      await service.unload();
      expect(service.phase, ModelPhase.available);
      expect(engine.ready, isFalse);

      expect(await service.ensureLoaded(), isTrue);
      expect(engine.loads, 2);
    });

    test('a bad file is downloaded again when asked', () async {
      await downloaded();
      engine.loadError = LlamaModelException('bad file');
      await service.ensureLoaded();
      engine.loadError = null;

      await service.redownload();
      expect(manager.removals, 1);
      expect(manager.downloads, 1);
      expect(service.phase, ModelPhase.available);

      expect(await service.ensureLoaded(), isTrue);
    });
  });

  group('generation', () {
    test('streams reply text, with reasoning off', () async {
      await ready();
      final deltas = <String>[];
      final result = service.generate([message('Hi')], params: params, onDelta: deltas.add);
      await pumpEventQueue();

      expect(service.isGenerating, isTrue);
      expect(engine.thinkingEnabled, isFalse);

      engine.emit('你');
      engine.emit('好');
      engine.finish();

      final reply = await result;
      expect(reply.text, '你好');
      expect(reply.truncated, isFalse);
      expect(deltas, ['你', '好']);
      expect(service.isGenerating, isFalse);
    });

    test('reports a reply cut off at the token limit', () async {
      await ready();
      final result = service.generate([message('Hi')], params: params, onDelta: (_) {});
      await pumpEventQueue();
      engine.emit('第一部分');
      engine.finish(atLimit: true);

      final reply = await result;
      expect(reply.text, '第一部分');
      expect(reply.truncated, isTrue);
    });

    test('refuses to generate without a loaded model', () async {
      await service.init();
      expect(
        () => service.generate([message('Hi')], params: params, onDelta: (_) {}),
        throwsA(isA<LlamaStateException>()),
      );
    });

    test('runs one generation at a time', () async {
      await ready();
      final first = service.generate([message('Hi')], params: params, onDelta: (_) {});
      await pumpEventQueue();

      expect(
        () => service.generate([message('Hi again')], params: params, onDelta: (_) {}),
        throwsA(isA<LlamaStateException>()),
      );

      engine.finish();
      await first;

      final second = service.generate([message('Hi again')], params: params, onDelta: (_) {});
      await pumpEventQueue();
      engine.emit('好');
      engine.finish();
      expect((await second).text, '好');
    });

    test('a failed generation frees the engine for the next one', () async {
      await ready();
      engine.generationError = LlamaInferenceException('decoder stopped');
      await expectLater(
        service.generate([message('Hi')], params: params, onDelta: (_) {}),
        throwsA(isA<LlamaInferenceException>()),
      );
      expect(service.isGenerating, isFalse);

      engine.generationError = null;
      final next = service.generate([message('Hi')], params: params, onDelta: (_) {});
      await pumpEventQueue();
      engine.emit('好');
      engine.finish();
      expect((await next).text, '好');
    });

    test('stopping asks the engine to cancel and keeps the text so far', () async {
      await ready();
      final result = service.generate([message('Hi')], params: params, onDelta: (_) {});
      await pumpEventQueue();
      engine.emit('一部分');

      service.stop();
      expect(engine.cancels, 1);

      engine.finish();
      expect((await result).text, '一部分');
    });
  });

  group('without a model store', () {
    test('downloading loads the model, as the browser does both at once', () async {
      service = createService(withStore: false);
      await service.init();
      expect(service.phase, ModelPhase.missing);

      await service.download();
      expect(engine.loads, 1);
      expect(service.phase, ModelPhase.ready);
    });

    test('releasing leaves a model that loads again on request', () async {
      service = createService(withStore: false);
      await service.download();
      await service.unload();
      expect(service.phase, ModelPhase.available);

      expect(await service.ensureLoaded(), isTrue);
      expect(engine.loads, 2);
    });
  });

  group('release', () {
    test('stops a download and disposes the engine', () async {
      await service.init();
      manager.stepDelay = const Duration(milliseconds: 20);
      final download = service.download();
      await until(() => service.downloadProgress != null);

      await service.dispose();
      await download;

      expect(engine.disposed, isTrue);
      expect(service.phase, ModelPhase.missing);
    });
  });
}
