import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/chat_controller.dart';
import 'core/load_mode.dart';
import 'core/model_service.dart';
import 'core/model_spec.dart';
import 'core/page_navigation.dart';
import 'core/settings_controller.dart';
import 'core/translate_controller.dart';

/// The objects the pages share, all created before the app starts.
class AppServices {
  AppServices({required this.settings, required this.model, PageNavigation? pages})
    : pages = pages ?? PageNavigation(),
      translate = TranslateController(model),
      chat = ChatController(model);

  final SettingsController settings;
  final ModelService model;
  final PageNavigation pages;
  final TranslateController translate;
  final ChatController chat;

  /// Looks for a downloaded model. The model itself is not loaded here: the
  /// first request loads it.
  void start() => unawaited(model.init());

  /// Switches to [spec] and remembers it for the next run.
  ///
  /// Returns false when a reply is being generated, since the engine cannot
  /// change under it.
  Future<bool> selectModel(ModelSpec spec) async {
    final switched = await model.selectModel(spec);
    if (switched) settings.modelId = spec.id;
    return switched;
  }

  /// Changes where the model runs and remembers it for the next run.
  ///
  /// A loaded model is released, so the next request loads it under the new
  /// plan.
  Future<void> selectLoadMode(LoadMode mode) async {
    settings.loadMode = mode;
    await model.setLoadMode(mode);
  }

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
  final spec = ModelCatalog.resolve(settings.modelId);

  if (kIsWeb) {
    // The browser downloads the model itself; there is no file to manage.
    return AppServices(
      settings: settings,
      model: ModelService(
        engine: LlamaEngine(LlamaBackend()),
        spec: spec,
        loadMode: settings.loadMode,
      ),
    );
  }

  final manager = await _downloadManager();
  return AppServices(
    settings: settings,
    model: ModelService(
      engine: LlamaEngine(LlamaBackend(), modelDownloadManager: manager),
      spec: spec,
      downloadManager: manager,
      loadMode: settings.loadMode,
    ),
  );
}

/// Keeps the model files in the app's own storage, which the system does not
/// clear for space the way it clears the cache.
Future<ModelDownloadManager> _downloadManager() async {
  try {
    final support = await getApplicationSupportDirectory();
    return DefaultModelDownloadManager.appPrivate(cacheDirectory: p.join(support.path, 'models'));
  } catch (_) {
    // Without a directory of its own, the model goes to the default cache.
    return DefaultModelDownloadManager();
  }
}
