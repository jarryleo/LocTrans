import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart';

import 'format.dart';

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

/// Owns the model file and the engine.
///
/// The file is downloaded only when the user asks for it, and loaded into
/// memory only when something needs it, so starting the app costs neither
/// network nor the memory the model takes. One generation runs at a time.
class ModelService extends ChangeNotifier {
  /// Creates a service that runs [source] on [engine].
  ///
  /// [downloadManager] stores the file on platforms with a file system, and
  /// checks it against [sha256] after each download. Leave it out on the web,
  /// where the browser downloads the model as part of loading it.
  ModelService({
    required LlamaEngine engine,
    required ModelSource source,
    ModelDownloadManager? downloadManager,
    String? sha256,
    ModelParams params = const ModelParams(contextSize: 8192),
  }) : _engine = engine,
       _source = source,
       _downloadManager = downloadManager,
       _sha256 = sha256,
       _params = params;

  final LlamaEngine _engine;
  final ModelSource _source;
  final ModelDownloadManager? _downloadManager;
  final String? _sha256;
  final ModelParams _params;

  ModelPhase _phase = ModelPhase.checking;
  String? _errorMessage;

  /// What to load next: the downloaded file, or on the web its address.
  LlamaModel? _model;
  Future<bool>? _loading;
  ModelDownloadController? _download;
  StreamSubscription<ModelDownloadTaskSnapshot>? _downloadEvents;
  StreamSubscription<LlamaCompletionChunk>? _generation;
  bool _isGenerating = false;
  bool _isVerifying = false;
  bool _disposed = false;

  double? _progress;
  int _receivedBytes = 0;
  int? _totalBytes;
  double? _bytesPerSecond;
  SpeedMeter? _speedMeter;

  ModelPhase get phase => _phase;

  /// Why the last download or load attempt failed, in [ModelPhase.failed].
  String? get errorMessage => _errorMessage;

  bool get isReady => _phase == ModelPhase.ready;

  /// Whether a generation is running, from any page.
  bool get isGenerating => _isGenerating;

  /// Whether the model is on disk, so it can be loaded without a download.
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

  /// Looks for a model file that is already on disk. Call it once at startup.
  Future<void> init() async {
    final manager = _downloadManager;
    if (manager == null) {
      // The browser keeps the model itself, so there is nothing to look for.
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

  /// Downloads the model file. Loading it waits for the first request.
  Future<void> download() async {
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
        options: ModelLoadOptions(sha256: _sha256),
      );
      _model = LlamaModel(ModelSource.path(entry.filePath));
      _setPhase(ModelPhase.available);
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
    try {
      await _engine.setModel(
        LlamaModel(_source),
        params: _params,
        download: ModelLoadOptions.defaults,
        onProgress: _applyProgress,
      );
      _model = LlamaModel(_source);
      _setPhase(ModelPhase.ready);
    } on LlamaException catch (error) {
      _fail(error);
    }
  }

  /// Cancels a running download. A later download resumes from the partial file.
  void cancelDownload() => _download?.cancel();

  /// Loads the model if it is not in memory yet.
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

  /// Releases the memory the model takes. The next request loads it again.
  Future<void> unload() async {
    if (_phase != ModelPhase.ready) return;
    try {
      await _engine.unloadModel();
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
    _generation = _engine.create(messages, params: params, enableThinking: false).listen(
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
    return GenerationResult(
      text.toString(),
      truncated: finishReason == LlamaFinishReason.length,
    );
  }

  /// Stops the running generation. The text produced so far is kept.
  void stop() {
    if (_isGenerating) _engine.cancelGeneration();
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _downloadEvents?.cancel();
    await _download?.dispose();
    _engine.cancelGeneration();
    await _generation?.cancel();
    await _engine.dispose();
    super.dispose();
  }

  Future<bool> _load(LlamaModel model) async {
    _setPhase(ModelPhase.loading);
    try {
      await _engine.setModel(model, params: _params);
    } on LlamaException catch (error) {
      if (!_disposed) _fail(error);
      return false;
    }
    if (_disposed) return false;
    _setPhase(ModelPhase.ready);
    return true;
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
