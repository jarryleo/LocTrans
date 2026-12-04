import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:llamadart/llamadart.dart';
import 'package:loctrans/core/load_mode.dart';
import 'package:loctrans/core/model_service.dart';
import 'package:loctrans/core/model_spec.dart';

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
  final source = testSpec.source;

  late FakeEngine engine;
  late FakeDownloadManager manager;
  late ModelService service;

  /// Creates a service with the model store, or without it as on the web.
  ModelService createService({bool withStore = true}) {
    return ModelService(
      engine: engine,
      spec: testSpec,
      downloadManager: withStore ? manager : null,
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
      expect(service.errorMessage, contains('network down'));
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
      expect(service.phase, ModelPhase.loading);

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

    test('loads on the CPU when the graphics card cannot hold the model', () async {
      await downloaded();
      engine.gpuLoadError = LlamaModelException(
        'ggml_vulkan: Device memory allocation of size 536870912 failed.\n'
        'ggml_vulkan: vk::Device::allocateMemory: ErrorOutOfDeviceMemory',
      );

      expect(await service.ensureLoaded(), isTrue);
      expect(service.phase, ModelPhase.ready);
      expect(service.usesCpuFallback, isTrue);
      expect(engine.loads, 2);
      expect(engine.loadedParams!.device, ComputeDevice.cpu);
      expect(engine.loadedParams!.gpuLayers, 0);

      // The model is remembered as CPU-only, so the next load skips the card.
      await service.unload();
      expect(service.usesCpuFallback, isFalse);
      expect(await service.ensureLoaded(), isTrue);
      expect(service.usesCpuFallback, isTrue);
      expect(engine.loads, 3);
    });

    test('notes when the fit put the whole model on the CPU', () async {
      await downloaded();
      engine.fitReport = const GpuMemoryFitReport(
        outcome: GpuMemoryFitOutcome.cpu,
        modelLayers: 36,
        gpuLayers: 0,
      );

      expect(await service.ensureLoaded(), isTrue);
      expect(service.usesCpuFallback, isTrue);
      // The load itself succeeded, so nothing was retried.
      expect(engine.loads, 1);
    });

    test('reports a failure that is not about the graphics card', () async {
      await downloaded();
      engine.loadError = LlamaModelException('unsupported model architecture');

      expect(await service.ensureLoaded(), isFalse);
      expect(service.phase, ModelPhase.failed);
      expect(service.usesCpuFallback, isFalse);
      // No CPU retry: the file itself is the problem.
      expect(engine.loads, 1);
    });

    test('fits a native GPU load to the free video memory', () {
      expect(defaultModelParams.contextSize, 8192);
      expect(defaultModelParams.gpuMemoryFit, isNotNull);
    });

    test('a GPU plan asks for the card and fits its memory', () async {
      await downloaded();
      await service.setLoadMode(LoadMode.gpu);
      expect(await service.ensureLoaded(), isTrue);

      final params = engine.loadedParams!;
      expect(params.device, ComputeDevice.gpu);
      expect(params.gpuLayers, ModelParams.maxGpuLayers);
      expect(params.gpuMemoryFit, isNotNull);
      expect(service.usesCpuFallback, isFalse);
    });

    test('a CPU plan keeps every layer on the processor', () async {
      await downloaded();
      await service.setLoadMode(LoadMode.cpu);
      expect(await service.ensureLoaded(), isTrue);

      final params = engine.loadedParams!;
      expect(params.device, ComputeDevice.cpu);
      expect(params.gpuLayers, 0);
      expect(params.gpuMemoryFit, isNull);
      expect(service.usesCpuFallback, isFalse);
    });

    test('switching the plan releases the loaded model', () async {
      await ready();
      await service.setLoadMode(LoadMode.cpu);
      expect(service.phase, ModelPhase.available);
      expect(engine.ready, isFalse);

      expect(await service.ensureLoaded(), isTrue);
      expect(engine.loads, 2);
      expect(engine.loadedParams!.device, ComputeDevice.cpu);
    });

    test('a GPU plan falls back to the CPU when the card fails', () async {
      await downloaded();
      engine.gpuLoadError = LlamaModelException(
        'ggml_vulkan: Device memory allocation of size 536870912 failed.',
      );
      await service.setLoadMode(LoadMode.gpu);

      expect(await service.ensureLoaded(), isTrue);
      expect(service.usesCpuFallback, isTrue);
      expect(engine.loadedParams!.device, ComputeDevice.cpu);

      // An explicit GPU choice is not remembered as CPU-only, so a reload
      // asks the card again.
      await service.unload();
      expect(await service.ensureLoaded(), isTrue);
      expect(engine.loads, 4);
    });

    test('a GPU the platform refuses also falls back to the CPU', () async {
      await downloaded();
      engine.gpuLoadError = LlamaUnsupportedException(
        'ComputeDevice.gpu is not available for llama.cpp on an iOS simulator.',
      );
      await service.setLoadMode(LoadMode.gpu);

      expect(await service.ensureLoaded(), isTrue);
      expect(service.usesCpuFallback, isTrue);
      expect(engine.loadedParams!.device, ComputeDevice.cpu);
    });

    test('probes the card the settings page shows', () async {
      await downloaded();
      engine.gpuSupported = true;
      engine.gpuDevices = const [
        GpuDeviceInfo(
          backend: GpuBackend.vulkan,
          mainGpu: 0,
          name: 'Vulkan0',
          description: 'Test GPU',
          deviceId: '',
          type: GpuDeviceType.discreteGpu,
          memoryFreeBytes: 5 * 1024 * 1024 * 1024,
          memoryTotalBytes: 6 * 1024 * 1024 * 1024,
        ),
      ];

      final report = await service.probeDevice();
      expect(service.deviceReport, same(report));
      expect(report.primaryGpu!.description, 'Test GPU');
      expect(report.recommendationFor(modelBytes: testSpec.sizeBytes).mode, LoadMode.gpu);
      // A second visit reuses the cached report.
      expect(await service.probeDevice(), same(report));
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
      await service.init();
      await service.download();
      await service.unload();
      expect(service.phase, ModelPhase.available);

      expect(await service.ensureLoaded(), isTrue);
      expect(engine.loads, 2);
    });

    test('the browser honors a CPU-only plan', () async {
      service = createService(withStore: false);
      await service.setLoadMode(LoadMode.cpu);
      await service.init();
      await service.download();

      expect(engine.loadedParams!.device, ComputeDevice.cpu);
      expect(engine.loadedParams!.gpuLayers, 0);
      expect(service.usesCpuFallback, isFalse);
    });

    test('the browser falls back to the CPU without WebGPU', () async {
      service = createService(withStore: false);
      await service.init();
      engine.gpuLoadError = LlamaUnsupportedException('WebGPU is not available in this browser.');
      await service.setLoadMode(LoadMode.gpu);
      await service.download();

      expect(service.phase, ModelPhase.ready);
      expect(engine.loadedParams!.device, ComputeDevice.cpu);
      expect(service.usesCpuFallback, isTrue);
    });
  });

  group('models', () {
    final other = ModelSpec(
      id: 'other-model',
      displayName: 'Other Model',
      parameterSize: '0.2B',
      quantization: 'Q4',
      summary: 'Another model for tests.',
      url: 'https://example.com/models/other.gguf',
      sizeBytes: 100,
      sha256: 'b' * 64,
    );

    test('switching to a model without a file offers its download', () async {
      await downloaded();
      expect(await service.selectModel(other), isTrue);

      expect(service.model.id, other.id);
      expect(service.phase, ModelPhase.missing);
      expect(service.hasModel, isFalse);
      expect(engine.loads, 0);
    });

    test('switching releases the loaded model from memory', () async {
      await ready();
      await service.selectModel(other);
      expect(engine.ready, isFalse);
    });

    test('switching is refused while a reply is streaming', () async {
      await ready();
      final result = service.generate([message('Hi')], params: params, onDelta: (_) {});
      await pumpEventQueue();

      expect(await service.selectModel(other), isFalse);
      expect(service.model.id, testSpec.id);

      engine.finish();
      await result;
    });

    test('a model downloaded after switching is recognised', () async {
      await service.init();
      await service.selectModel(other);
      expect(service.isInstalled(other), isFalse);

      await service.download();
      expect(service.phase, ModelPhase.available);
      expect(service.isInstalled(other), isTrue);
    });

    test('removing the selected model needs a download again', () async {
      await downloaded();
      expect(service.isInstalled(testSpec), isTrue);

      await service.removeModel(testSpec);
      expect(manager.removals, 1);
      expect(service.hasModel, isFalse);
      expect(service.phase, ModelPhase.missing);
      expect(service.isInstalled(testSpec), isFalse);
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
