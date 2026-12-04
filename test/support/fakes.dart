import 'dart:async';

import 'package:llamadart/llamadart.dart';
import 'package:loctrans/core/model_spec.dart';

/// The model the tests run, kept tiny so checks read clearly.
final ModelSpec testSpec = ModelSpec(
  id: 'test-model',
  displayName: 'Test Model',
  parameterSize: '0.1B',
  quantization: 'Q4',
  summary: 'A model for tests.',
  url: 'https://example.com/models/model.gguf',
  sizeBytes: FakeDownloadManager.sizeBytes,
  sha256: 'a' * 64,
);

/// An engine that loads whatever it is given, and replies with whatever a
/// test sends it.
class FakeEngine implements LlamaEngine {
  /// Holds the next load open until completed, for testing loading states.
  Completer<void>? loadGate;

  /// Thrown by the next load when set.
  LlamaException? loadError;

  /// Thrown by the next generation when set.
  LlamaException? generationError;

  /// Thrown by loads that ask for a GPU, the way a card without room fails.
  /// Loads that ask for the CPU still succeed.
  LlamaException? gpuLoadError;

  /// Parameters the last load that succeeded received.
  ModelParams? loadedParams;

  /// What the next GPU memory fit report says, as a fitted load would set it.
  GpuMemoryFitReport? fitReport;

  /// The GPU-class devices the probe reports.
  List<GpuDeviceInfo> gpuDevices = const [];

  /// Whether the probe says the runtime has a GPU path.
  bool gpuSupported = false;

  /// The device memory the probe reports.
  ({int total, int free}) vram = (total: 0, free: 0);

  @override
  Future<GpuMemoryFitReport?> getGpuMemoryFitReport() async => fitReport;

  @override
  Future<bool> isGpuSupported() async => gpuSupported;

  @override
  Future<({int total, int free})> getVramInfo() async => vram;

  @override
  Future<List<GpuDeviceInfo>> listGpuDevices({List<GpuBackend> probeBackends = const []}) async =>
      gpuDevices;

  bool ready = false;
  bool disposed = false;
  int loads = 0;
  int cancels = 0;

  /// The messages of the generation that is running.
  List<LlamaChatMessage>? request;

  /// Whether the running generation was asked to reason.
  bool? thinkingEnabled;

  StreamController<LlamaCompletionChunk>? _generation;

  @override
  bool get isReady => ready;

  @override
  Future<void> setModel(
    LlamaModel model, {
    ModelParams params = const ModelParams(),
    ModelLoadOptions download = ModelLoadOptions.defaults,
    ModelDownloadProgressCallback? onProgress,
  }) async {
    loads++;
    final gate = loadGate;
    if (gate != null) await gate.future;
    final error = loadError;
    if (error != null) throw error;
    final gpuError = gpuLoadError;
    if (gpuError != null && params.device != ComputeDevice.cpu) throw gpuError;
    loadedParams = params;
    ready = true;
  }

  @override
  Stream<LlamaCompletionChunk> create(
    List<LlamaChatMessage> messages, {
    GenerationParams? params,
    List<ToolDefinition>? tools,
    ToolChoice? toolChoice,
    bool parallelToolCalls = false,
    bool enableThinking = true,
    Map<String, dynamic>? responseFormat,
    String? sourceLangCode,
    String? targetLangCode,
    Map<String, dynamic>? chatTemplateKwargs,
    DateTime? templateNow,
  }) {
    if (!ready) throw LlamaStateException('The model is not loaded.');
    final error = generationError;
    if (error != null) return Stream<LlamaCompletionChunk>.error(error);
    request = messages;
    thinkingEnabled = enableThinking;
    return (_generation = StreamController<LlamaCompletionChunk>()).stream;
  }

  /// Sends [text] to the running generation.
  void emit(String text) => _generation!.add(_chunk({'content': text}));

  /// Ends the running generation. [atLimit] marks the reply as cut short.
  void finish({bool atLimit = false}) {
    final generation = _generation!;
    generation.add(_chunk(const <String, dynamic>{}, finishReason: atLimit ? 'length' : 'stop'));
    unawaited(generation.close());
  }

  static LlamaCompletionChunk _chunk(Map<String, dynamic> delta, {String? finishReason}) {
    return LlamaCompletionChunk.fromJson({
      'id': 'chunk',
      'object': 'chat.completion.chunk',
      'created': 0,
      'model': 'fake',
      'choices': [
        {'index': 0, 'delta': delta, if (finishReason != null) 'finish_reason': finishReason},
      ],
    });
  }

  @override
  void cancelGeneration() => cancels++;

  @override
  Future<void> unloadModel() async {
    ready = false;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    ready = false;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A model store that keeps one entry in memory, and reports progress while
/// a "download" runs.
class FakeDownloadManager implements ModelDownloadManager {
  /// How long each progress step of a download takes.
  Duration stepDelay = Duration.zero;

  static const int sizeBytes = 200;

  ModelCacheEntry? entry;

  /// Thrown at the end of the next download when set.
  LlamaException? downloadError;

  /// The checksum the last download was asked to verify.
  String? requestedChecksum;

  int downloads = 0;
  int removals = 0;

  /// A cache entry for [source], as a finished download would leave it.
  static ModelCacheEntry entryFor(ModelSource source, {String? sha256}) {
    return ModelCacheEntry(
      sourceCanonicalKey: source.canonicalKey,
      cacheKey: source.cacheKey,
      fileName: source.fileName,
      filePath: '/models/${source.fileName}',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
      bytes: sizeBytes,
      sha256: sha256,
    );
  }

  @override
  Future<ModelCacheEntry> ensureModel(
    ModelSource source, {
    ModelLoadOptions options = ModelLoadOptions.defaults,
    ModelDownloadProgressCallback? onProgress,
  }) async {
    if (options.cachePolicy == ModelCachePolicy.cacheOnly) {
      final cached = entry;
      if (cached == null || cached.cacheKey != source.cacheKey) {
        throw LlamaStateException('No cached model is available.');
      }
      return cached;
    }
    downloads++;
    requestedChecksum = options.sha256;
    for (var received = 0; received <= sizeBytes; received += 50) {
      if (options.cancelToken?.isCancelled ?? false) {
        throw LlamaStateException('Model download was cancelled.');
      }
      onProgress?.call(ModelDownloadProgress(receivedBytes: received, totalBytes: sizeBytes));
      await Future<void>.delayed(stepDelay);
    }
    final error = downloadError;
    if (error != null) throw error;
    return entry = entryFor(source, sha256: options.sha256);
  }

  @override
  Future<List<ModelCacheEntry>> list({String? cacheDirectory}) async => [if (entry != null) entry!];

  @override
  Future<ModelCacheEntry?> get(String cacheKey, {String? cacheDirectory}) async {
    return entry?.cacheKey == cacheKey ? entry : null;
  }

  @override
  Future<void> remove(String cacheKey, {String? cacheDirectory}) async {
    removals++;
    if (entry?.cacheKey == cacheKey) entry = null;
  }

  @override
  Future<void> clear({String? cacheDirectory}) async {
    entry = null;
  }

  @override
  Future<List<ModelCacheEntry>> prune({
    Duration? maxAge,
    int? maxBytes,
    String? cacheDirectory,
  }) async {
    final removed = entry;
    entry = null;
    return removed == null ? [] : [removed];
  }
}
