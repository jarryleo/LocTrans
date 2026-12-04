import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart';

import 'format.dart';
import 'load_mode.dart';
import 'model_spec.dart';

/// Where the model stands from the user's point of view.
enum ModelPhase {
  /// Looking for a model file that an earlier download left on disk.
  checking,

  /// No usable model file; the user has to download one.
  missing,

  /// The model file is being downloaded.
  downloading,

  /// The model file is on disk but not in memory.
  available,

  /// The model is being loaded into memory.
  loading,

  /// The model is in memory and ready to generate.
  ready,

  /// The last download or load attempt failed; see [ModelService.errorMessage].
  failed;

  /// Whether the user has something to do, or wait for, before the model can
  /// be used. The other phases are reported by the pages themselves.
  bool get needsAttention => switch (this) {
    checking || downloading || loading || failed || missing => true,
    available || ready => false,
  };

  /// Whether a request may start and see the model loaded on its way.
  bool get canLoad => this == available || this == ready;
}

/// The text one generation produced.
class GenerationResult {
  const GenerationResult(this.text, {this.truncated = false});

  final String text;

  /// Whether the reply was cut off at the token limit before it was done.
  final bool truncated;
}

/// Load parameters the app uses when the caller does not pick its own.
///
/// Native builds fit the GPU offload to the video memory that is actually free
/// first, so a model larger than the card loads partly or wholly on the CPU
/// instead of failing to allocate. The web runtime rejects that option.
ModelParams get defaultModelParams => kIsWeb
    ? const ModelParams(contextSize: 8192)
    : const ModelParams(contextSize: 8192, gpuMemoryFit: GpuMemoryFit());

/// Owns the model file and the engine.
///
/// One model of [ModelCatalog] is selected at a time. The file is downloaded
/// only when the user asks for it, and loaded into memory only when something
/// needs it, so starting the app costs neither network nor the memory the
/// model takes. One generation runs at a time.
class ModelService extends ChangeNotifier {
  /// Creates a service that runs [spec] on [engine].
  ///
  /// [downloadManager] stores the file on platforms with a file system, and
  /// checks it against [ModelSpec.sha256] after each download. Leave it out on
  /// the web, where the browser downloads the model as part of loading it.
  ModelService({
    required LlamaEngine engine,
    required ModelSpec spec,
    ModelDownloadManager? downloadManager,
    ModelParams? params,
    LoadMode loadMode = LoadMode.auto,
  }) : _engine = engine,
       _spec = spec,
       _source = spec.source,
       _downloadManager = downloadManager,
       _params = params ?? defaultModelParams,
       _loadMode = loadMode;

  final LlamaEngine _engine;
  final ModelDownloadManager? _downloadManager;
  final ModelParams _params;

  /// Where the model runs; the user picks it in settings.
  LoadMode _loadMode;

  /// The selected model, and where its file comes from.
  ModelSpec _spec;
  ModelSource _source;

  ModelPhase _phase = ModelPhase.checking;
  String? _errorMessage;

  /// The models of [ModelCatalog] whose files are on disk, as last checked.
  final Set<String> _installed = {};

  /// What to load next: the downloaded file, or on the web its address.
  LlamaModel? _model;
  Future<bool>? _loading;
  Future<void>? _downloadJob;
  ModelDownloadController? _download;
  StreamSubscription<ModelDownloadTaskSnapshot>? _downloadEvents;
  StreamSubscription<LlamaCompletionChunk>? _generation;
  bool _isGenerating = false;
  bool _isVerifying = false;
  bool _disposed = false;

  /// Whether the loaded model runs on the CPU because its GPU attempt failed.
  bool _onCpuFallback = false;

  /// Models that already failed on the GPU in this session, so a later load
  /// goes straight to the CPU instead of failing and retrying again.
  final Set<String> _cpuOnlyModels = {};

  /// The hardware the settings page shows, probed once and kept.
  DeviceReport? _deviceReport;
  Future<DeviceReport>? _probingDevice;

  double? _progress;
  int _receivedBytes = 0;
  int? _totalBytes;
  double? _bytesPerSecond;
  SpeedMeter? _speedMeter;

  ModelPhase get phase => _phase;

  /// The selected model.
  ModelSpec get model => _spec;

  /// Name of the selected model, ready for the interface.
  String get displayName => _spec.displayName;

  /// Why the last download or load attempt failed, in [ModelPhase.failed].
  String? get errorMessage => _errorMessage;

  bool get isReady => _phase == ModelPhase.ready;

  /// Whether the model in memory runs on the CPU because the graphics card
  /// could not hold it, such as a small-VRAM card under Vulkan.
  bool get usesCpuFallback => _onCpuFallback;

  /// Where the user asked the model to run.
  LoadMode get loadMode => _loadMode;

  /// The device probe the settings page shows, or null until it has run.
  DeviceReport? get deviceReport => _deviceReport;

  /// Whether [probeDevice] is still asking the engine about the hardware.
  bool get isProbingDevice => _probingDevice != null;

  /// Whether a generation is running, from any page.
  bool get isGenerating => _isGenerating;

  /// Whether the selected model is on disk, so it can be loaded without a
  /// download.
  bool get hasModel => _model != null;

  /// Download completion from 0 to 1, or null while the total size is unknown.
  double? get downloadProgress => _progress;

  /// Whether the downloaded file is being checked against its checksum.
  bool get isVerifying => _isVerifying;

  int get receivedBytes => _receivedBytes;
  int? get totalBytes => _totalBytes;
  double? get bytesPerSecond => _bytesPerSecond;

  /// Estimated time until the download ends, when a speed is known.
  Duration? get remaining {
    final speed = _bytesPerSecond;
    final total = _totalBytes;
    if (speed == null || speed <= 0 || total == null) return null;
    return Duration(microseconds: ((total - _receivedBytes) / speed * 1e6).round());
  }

  bool get _busy => switch (_phase) {
    ModelPhase.checking || ModelPhase.downloading || ModelPhase.loading => true,
    _ => _isGenerating,
  };

  /// Whether [model] has a file on disk.
  ///
  /// The selected model answers from its own state; the others are answered
  /// from the last [refreshInstalled] check.
  bool isInstalled(ModelSpec model) =>
      model.id == _spec.id ? hasModel : _installed.contains(model.id);

  /// Looks for a model file that is already on disk. Call it once at startup.
  Future<void> init() async {
    await _probe();
    await refreshInstalled();
  }

  /// Checks which models of [ModelCatalog] are already downloaded.
  ///
  /// Settings calls this when it opens, so a model deleted from the disk by an
  /// older build or by hand is reported as missing.
  Future<void> refreshInstalled() async {
    final manager = _downloadManager;
    _installed.clear();
    if (manager == null) {
      // The browser keeps the model itself, so there is nothing to look for.
      _notify();
      return;
    }
    for (final model in ModelCatalog.models) {
      if (model.id == _spec.id) {
        if (hasModel) _installed.add(model.id);
        continue;
      }
      try {
        if (await manager.get(model.source.cacheKey) != null) {
          _installed.add(model.id);
        }
      } on LlamaException {
        // An unreadable entry is the same as a missing one here.
      }
    }
    _notify();
  }

  /// Looks for the selected model's file on disk, without loading it.
  Future<void> _probe() async {
    final manager = _downloadManager;
    if (manager == null) {
      _model = null;
      _setPhase(ModelPhase.missing);
      return;
    }
    try {
      final entry = await manager.ensureModel(
        _source,
        options: ModelLoadOptions(cachePolicy: ModelCachePolicy.cacheOnly),
      );
      _model = LlamaModel(ModelSource.path(entry.filePath));
      _setPhase(ModelPhase.available);
    } on LlamaException {
      // Nothing usable on disk: the file is missing, or no longer matches
      // what was downloaded.
      _model = null;
      _setPhase(ModelPhase.missing);
    }
  }

  /// Asks the engine what this device can do, and caches the answer.
  ///
  /// Settings calls this when it opens, so the user sees which card the model
  /// would use and which plan fits it. A runtime that cannot answer says so
  /// through an empty report rather than an error, since the app still works.
  Future<DeviceReport> probeDevice() {
    final cached = _deviceReport;
    if (cached != null) return Future.value(cached);
    final pending = _probingDevice;
    if (pending != null) return pending;
    return _probingDevice = _probeDevice().whenComplete(() => _probingDevice = null);
  }

  Future<DeviceReport> _probeDevice() async {
    var gpuSupported = false;
    var vram = (total: 0, free: 0);
    var devices = const <GpuDeviceInfo>[];
    if (!_disposed) {
      try {
        gpuSupported = await _engine.isGpuSupported();
      } catch (_) {
        // A backend that cannot answer has no GPU path to report either.
      }
      try {
        vram = await _engine.getVramInfo();
      } catch (_) {
        // The device memory is a hint, not a requirement.
      }
      try {
        devices = await _engine.listGpuDevices(probeBackends: _probeBackends);
      } catch (_) {
        // Keep the support flag and whatever memory the backend reported.
      }
    }
    final report = DeviceReport(devices: devices, gpuSupported: gpuSupported, vram: vram);
    _deviceReport = report;
    _notify();
    return report;
  }

  /// The GPU modules to load before enumerating devices: the ones this
  /// platform's bundled runtime can actually run.
  static List<GpuBackend> get _probeBackends => switch (defaultTargetPlatform) {
    TargetPlatform.windows || TargetPlatform.linux => const [GpuBackend.vulkan, GpuBackend.cuda],
    TargetPlatform.macOS || TargetPlatform.iOS => const [GpuBackend.metal],
    TargetPlatform.android => const [GpuBackend.vulkan],
    _ => const [],
  };

  /// Switches to [model], which may already be on disk or need a download.
  ///
  /// Anything in flight for the previous model is stopped first; the caller's
  /// next request loads the new one. Returns false when a reply is being
  /// generated, because the engine cannot change under it.
  Future<bool> selectModel(ModelSpec model) async {
    if (_disposed) return false;
    if (model.id == _spec.id) return true;
    if (_isGenerating) return false;
    _download?.cancel();
    final download = _downloadJob;
    if (download != null) await download;
    final loading = _loading;
    if (loading != null) await loading;
    if (_disposed) return false;

    await _releaseEngineModel();
    _spec = model;
    _source = model.source;
    _model = null;
    _resetProgress();
    _setPhase(ModelPhase.checking);
    await _probe();
    await refreshInstalled();
    return true;
  }

  /// Downloads the selected model's file. Loading it waits for the first
  /// request.
  Future<void> download() {
    final running = _downloadJob;
    if (running != null) return running;
    return _downloadJob = _startDownload().whenComplete(() => _downloadJob = null);
  }

  Future<void> _startDownload() async {
    if (_busy || hasModel) return;
    final manager = _downloadManager;
    if (manager == null) return _downloadInBrowser();

    final controller = ModelDownloadController(manager: manager);
    _download = controller;
    _resetProgress();
    _speedMeter = SpeedMeter();
    _downloadEvents = controller.snapshots.listen(_onDownloadEvent);
    _setPhase(ModelPhase.downloading);
    try {
      final entry = await controller.start(
        _source,
        options: ModelLoadOptions(sha256: _spec.sha256),
      );
      _model = LlamaModel(ModelSource.path(entry.filePath));
      _setPhase(ModelPhase.available);
      await refreshInstalled();
    } on LlamaException {
      // The failed or cancelled snapshot has already set the phase.
    } finally {
      await _downloadEvents?.cancel();
      _downloadEvents = null;
      _speedMeter = null;
      await controller.dispose();
      if (identical(_download, controller)) _download = null;
    }
  }

  /// On the web the browser downloads a model while loading it, so this ends
  /// with the model in memory.
  Future<void> _downloadInBrowser() async {
    _resetProgress();
    _setPhase(ModelPhase.downloading);
    var fellBack = false;
    try {
      await _engine.setModel(
        LlamaModel(_source),
        params: _paramsForMode,
        download: ModelLoadOptions.defaults,
        onProgress: _applyProgress,
      );
    } on LlamaException catch (error) {
      if (_loadMode == LoadMode.cpu || !_isGpuLoadFailure(error)) {
        _fail(error);
        return;
      }
      // A browser without WebGPU cannot honor an explicit GPU choice, but the
      // CPU runtime still runs the model.
      try {
        await _engine.unloadModel();
      } on LlamaException {
        // Nothing to release, or the failed attempt left nothing usable.
      }
      try {
        await _engine.setModel(
          LlamaModel(_source),
          params: _cpuParams,
          download: ModelLoadOptions.defaults,
          onProgress: _applyProgress,
        );
        fellBack = true;
      } on LlamaException catch (cpuError) {
        _fail(cpuError);
        return;
      }
    }
    if (_disposed) return;
    _onCpuFallback = fellBack;
    _model = LlamaModel(_source);
    _setPhase(ModelPhase.ready);
  }

  /// Cancels a running download. A later download resumes from the partial file.
  void cancelDownload() => _download?.cancel();

  /// Loads the selected model if it is not in memory yet.
  ///
  /// Returns whether the model is ready to use. It is false for a model that
  /// still has to be downloaded, or that failed to load.
  Future<bool> ensureLoaded() async {
    if (_disposed) return false;
    if (_phase == ModelPhase.ready) return true;
    final pending = _loading;
    if (pending != null) return pending;
    final model = _model;
    if (model == null) return false;
    return _loading = _load(model).whenComplete(() => _loading = null);
  }

  /// Changes where the model runs.
  ///
  /// A model already in memory is released, because a load cannot change its
  /// device; the next request loads it again under [mode]. A reply that is
  /// streaming keeps its model until it ends.
  Future<void> setLoadMode(LoadMode mode) async {
    if (mode == _loadMode) return;
    _loadMode = mode;
    if (mode == LoadMode.gpu) {
      // The user asked for the card, so forget this session's failures that
      // sent earlier loads to the CPU.
      _cpuOnlyModels.clear();
    }
    _notify();
    if (_disposed || _phase != ModelPhase.ready || _isGenerating) return;
    await _releaseEngineModel();
    if (_disposed) return;
    _setPhase(hasModel ? ModelPhase.available : ModelPhase.missing);
  }

  /// Releases the memory the model takes. The next request loads it again.
  Future<void> unload() async {
    if (_phase != ModelPhase.ready) return;
    try {
      await _engine.unloadModel();
      _onCpuFallback = false;
      _setPhase(hasModel ? ModelPhase.available : ModelPhase.missing);
    } on LlamaException catch (error) {
      _fail(error);
    }
  }

  /// Repeats whatever failed: the download, or the load of a downloaded file.
  Future<void> retry() => hasModel ? ensureLoaded() : download();

  /// Deletes a downloaded file that will not load, and downloads it again.
  Future<void> redownload() async {
    final manager = _downloadManager;
    if (manager == null || _phase != ModelPhase.failed || !hasModel) return;
    _model = null;
    try {
      await manager.remove(_source.cacheKey);
    } on LlamaException {
      // Nothing cached to remove, or another caller holds the entry. The
      // download reports either case if it matters.
    }
    await download();
  }

  /// Deletes [model]'s file from the disk to free the space it takes.
  ///
  /// The selected model is released from memory first, and afterwards needs a
  /// download again. Nothing is deleted while a download, a load or a reply is
  /// running.
  Future<void> removeModel(ModelSpec model) async {
    final manager = _downloadManager;
    if (manager == null || _busy) return;
    if (model.id == _spec.id) {
      await _releaseEngineModel();
      _model = null;
    }
    try {
      await manager.remove(model.source.cacheKey);
    } on LlamaException {
      // Nothing cached to remove, or another caller holds the entry.
    }
    if (model.id == _spec.id && !_disposed) _setPhase(ModelPhase.missing);
    await refreshInstalled();
  }

  /// Generates a reply to [messages], calling [onDelta] with each piece of
  /// reply text as it arrives.
  Future<GenerationResult> generate(
    List<LlamaChatMessage> messages, {
    required GenerationParams params,
    required void Function(String delta) onDelta,
  }) async {
    if (_isGenerating) {
      throw LlamaStateException('A generation is already running.');
    }
    if (!isReady) {
      throw LlamaStateException('The model is not loaded.');
    }

    final text = StringBuffer();
    LlamaFinishReason? finishReason;
    final done = Completer<void>();
    _isGenerating = true;
    _notify();
    // A small model is faster, and its replies no worse, without reasoning.
    _generation = _engine
        .create(messages, params: params, enableThinking: false)
        .listen(
          (chunk) {
            finishReason = chunk.finishReason ?? finishReason;
            if (chunk.text.isEmpty) return;
            text.write(chunk.text);
            onDelta(chunk.text);
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!done.isCompleted) done.completeError(error, stackTrace);
          },
          onDone: () {
            if (!done.isCompleted) done.complete();
          },
          cancelOnError: true,
        );
    try {
      await done.future;
    } finally {
      await _generation?.cancel();
      _generation = null;
      _isGenerating = false;
      _notify();
    }
    return GenerationResult(text.toString(), truncated: finishReason == LlamaFinishReason.length);
  }

  /// Stops the running generation. The text produced so far is kept.
  void stop() {
    if (_isGenerating) _engine.cancelGeneration();
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    final download = _download;
    _disposed = true;
    await _downloadEvents?.cancel();
    _downloadEvents = null;
    await download?.dispose();
    if (download != null) {
      // A download cut short by the app closing leaves nothing to load.
      _download = null;
      _phase = ModelPhase.missing;
    }
    _engine.cancelGeneration();
    await _generation?.cancel();
    await _engine.dispose();
    super.dispose();
  }

  Future<bool> _load(LlamaModel model) async {
    _setPhase(ModelPhase.loading);
    // Only automatic lets an earlier failure remember the model as CPU-only;
    // a user who picked the GPU means it.
    final cpuOnly = _loadMode == LoadMode.auto && _cpuOnlyModels.contains(_spec.id);
    final params = cpuOnly ? _cpuParams : _paramsForMode;
    try {
      await _engine.setModel(model, params: params);
    } on LlamaException catch (error) {
      if (_loadMode == LoadMode.cpu || !_isGpuLoadFailure(error)) {
        if (!_disposed) _fail(error);
        return false;
      }
      // A graphics card out of memory is not a model problem: load it on the
      // CPU rather than leaving the user with a model that never runs.
      if (!await _loadOnCpu(model)) return false;
    }
    if (_disposed) return false;
    if (cpuOnly) _onCpuFallback = true;
    if (!_onCpuFallback && _loadMode != LoadMode.cpu) {
      _onCpuFallback = await _fitSaysCpu();
    }
    _setPhase(ModelPhase.ready);
    return true;
  }

  /// Whether the load's own report says no layer fit in the card's free
  /// memory, so the model ended up on the CPU.
  Future<bool> _fitSaysCpu() async {
    try {
      final report = await _engine.getGpuMemoryFitReport();
      return report?.outcome == GpuMemoryFitOutcome.cpu;
    } catch (_) {
      // A runtime that cannot report the fit is no reason to fail the load.
      return false;
    }
  }

  /// Load parameters for the mode the user chose.
  ///
  /// The automatic plan is the default parameters; the GPU plan demands the
  /// card and still fits the layer count to its free memory, which keeps a
  /// Vulkan or CUDA load from failing to allocate. The web runtime rejects
  /// the fit, so the browser asks for the card directly.
  ModelParams get _paramsForMode => switch (_loadMode) {
    LoadMode.auto => _params,
    LoadMode.gpu => _params.copyWith(
      device: ComputeDevice.gpu,
      gpuLayers: ModelParams.maxGpuLayers,
      gpuMemoryFit: kIsWeb ? null : const GpuMemoryFit(),
      clearGpuMemoryFit: kIsWeb,
    ),
    LoadMode.cpu => _cpuParams,
  };

  /// Load parameters that keep every layer on the CPU, whatever the chosen
  /// mode asked for.
  ModelParams get _cpuParams =>
      _params.copyWith(device: ComputeDevice.cpu, gpuLayers: 0, clearGpuMemoryFit: true);

  /// Retries [model] on the CPU after its GPU attempt failed. Returns whether
  /// the model got loaded.
  Future<bool> _loadOnCpu(LlamaModel model) async {
    debugPrint('LocTrans: the GPU load failed, retrying on the CPU.');
    try {
      await _engine.unloadModel();
    } on LlamaException {
      // Nothing to release, or the failed attempt left nothing usable.
    }
    if (_disposed) return false;
    try {
      await _engine.setModel(model, params: _cpuParams);
    } on LlamaException catch (error) {
      if (!_disposed) _fail(error);
      return false;
    }
    if (_disposed) return false;
    if (_loadMode == LoadMode.auto) _cpuOnlyModels.add(_spec.id);
    _onCpuFallback = true;
    return true;
  }

  /// Whether [error] says the graphics card could not take the model, as
  /// opposed to a broken file or an unsupported architecture.
  static bool _isGpuLoadFailure(LlamaException error) {
    if (error is LlamaGpuMemoryFitException) return true;
    final message = error.toString().toLowerCase();
    // The runtime refusing a device it cannot provide is a GPU problem too:
    // an iOS simulator, a platform without the module, a browser without
    // WebGPU. Trying the CPU is the right answer for all of them.
    if (error is LlamaUnsupportedException) {
      return _gpuUnavailableHints.any(message.contains);
    }
    return _gpuFailureHints.any(message.contains);
  }

  /// What a runtime says when it cannot run the model on a GPU at all.
  static const _gpuUnavailableHints = ['computedevice.gpu', 'webgpu', 'no gpu device'];

  /// What a backend says when its device memory runs out.
  static const _gpuFailureHints = [
    'vulkan',
    'outofdevicememory',
    'out of device memory',
    'device memory allocation',
    'ggml_metal',
    'cuda',
  ];

  /// Frees the memory the engine holds, so the file can be deleted or replaced.
  Future<void> _releaseEngineModel() async {
    if (_phase != ModelPhase.ready) return;
    try {
      await _engine.unloadModel();
      _onCpuFallback = false;
    } on LlamaException {
      // The next load replaces whatever is held either way.
    }
  }

  void _onDownloadEvent(ModelDownloadTaskSnapshot snapshot) {
    switch (snapshot.stage) {
      case ModelDownloadTaskStage.idle:
      case ModelDownloadTaskStage.resolving:
      case ModelDownloadTaskStage.checkingCache:
        break;
      case ModelDownloadTaskStage.downloading:
        _isVerifying = false;
        _applyProgress(snapshot.progress, fraction: snapshot.fraction);
      case ModelDownloadTaskStage.verifying:
        _isVerifying = true;
        _progress = 1;
        _bytesPerSecond = null;
      case ModelDownloadTaskStage.ready:
        _isVerifying = false;
        _progress = 1;
      case ModelDownloadTaskStage.failed:
        _fail(snapshot.errorMessage ?? 'The model could not be downloaded.');
      case ModelDownloadTaskStage.cancelled:
        // Cancelling is the user's choice, so offer the download again.
        _setPhase(ModelPhase.missing);
    }
    _notify();
  }

  void _applyProgress(ModelDownloadProgress? progress, {double? fraction}) {
    _receivedBytes = progress?.receivedBytes ?? 0;
    _totalBytes = progress?.totalBytes;
    _progress = fraction ?? progress?.fraction;
    final meter = _speedMeter;
    if (meter != null && _receivedBytes > 0) {
      _bytesPerSecond = meter.sample(_receivedBytes) ?? _bytesPerSecond;
    }
  }

  void _resetProgress() {
    _progress = null;
    _receivedBytes = 0;
    _totalBytes = null;
    _bytesPerSecond = null;
    _isVerifying = false;
  }

  void _setPhase(ModelPhase phase) {
    _phase = phase;
    _errorMessage = null;
    _notify();
  }

  void _fail(Object error) {
    _phase = ModelPhase.failed;
    _errorMessage = error is LlamaException ? error.message : '$error';
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }
}
