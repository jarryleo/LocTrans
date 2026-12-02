import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/chat_controller.dart';
import 'core/model_service.dart';
import 'core/model_spec.dart';
import 'core/settings_controller.dart';
import 'core/translate_controller.dart';

/// The objects the pages share, all created before the app starts.
class AppServices {
  AppServices({required this.settings, required this.model})
    : translate = TranslateController(model),
      chat = ChatController(model);

  final SettingsController settings;
  final ModelService model;
  final TranslateController translate;
  final ChatController chat;

  /// Looks for a downloaded model. The model itself is not loaded here: the
  /// first request loads it.
  void start() => unawaited(model.init());

  /// Releases the model and the engine. Await this before the app exits.
  Future<void> dispose() async {
    translate.dispose();
    chat.dispose();
    settings.dispose();
    await model.dispose();
  }
}

/// Creates the services for the platform the app runs on.
Future<AppServices> bootstrap() async {
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsController(prefs)..load();

  if (kIsWeb) {
    // The browser downloads the model itself; there is no file to manage.
    return AppServices(
      settings: settings,
      model: ModelService(engine: LlamaEngine(LlamaBackend()), source: ModelSpec.source),
    );
  }

  final manager = await _downloadManager();
  return AppServices(
    settings: settings,
    model: ModelService(
      engine: LlamaEngine(LlamaBackend(), modelDownloadManager: manager),
      source: ModelSpec.source,
      downloadManager: manager,
      sha256: ModelSpec.sha256,
    ),
  );
}

/// Keeps the model file in the app's own storage, which the system does not
/// clear for space the way it clears the cache.
Future<ModelDownloadManager> _downloadManager() async {
  try {
    final support = await getApplicationSupportDirectory();
    return DefaultModelDownloadManager.appPrivate(
      cacheDirectory: p.join(support.path, 'models'),
    );
  } catch (_) {
    // Without a directory of its own, the model goes to the default cache.
    return DefaultModelDownloadManager();
  }
}
