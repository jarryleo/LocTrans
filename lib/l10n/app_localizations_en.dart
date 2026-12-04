// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navTranslate => 'Translate';

  @override
  String get navChat => 'Chat';

  @override
  String get navSettings => 'Settings';

  @override
  String get startupFailedTitle => 'LocTrans could not start';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionRedownload => 'Download again';

  @override
  String get actionDownload => 'Download';

  @override
  String get actionSwitch => 'Switch';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionCopied => 'Copied';

  @override
  String get actionPaste => 'Paste';

  @override
  String get actionClear => 'Clear';

  @override
  String get actionStop => 'Stop';

  @override
  String get actionSend => 'Send';

  @override
  String get actionReleaseMemory => 'Free memory';

  @override
  String get actionOpenSettings => 'Open settings';

  @override
  String get actionNewChat => 'New chat';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAppearanceSubtitle =>
      'Choose the interface colours. Changes apply immediately.';

  @override
  String get themeFollowSystem => 'System';

  @override
  String get themeFollowSystemSubtitle =>
      'Match the system\'s light or dark setting';

  @override
  String get themeLight => 'Light';

  @override
  String get themeLightSubtitle => 'Always use the light interface';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeDarkSubtitle => 'Always use the dark interface';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSubtitle =>
      'Interface language. Changes apply immediately.';

  @override
  String get languageSystem => 'System language';

  @override
  String get languageSystemSubtitle => 'Follow the language set on this device';

  @override
  String get settingsLoadMode => 'Model loading';

  @override
  String get settingsLoadModeSubtitle =>
      'Where the model runs in memory. A change applies the next time the model loads.';

  @override
  String get loadModeAuto => 'Automatic (recommended)';

  @override
  String get loadModeAutoSubtitle =>
      'Puts as many layers on the graphics card as its free memory holds, and keeps the rest on the CPU.';

  @override
  String get loadModeGpu => 'GPU acceleration';

  @override
  String get loadModeGpuSubtitle =>
      'Prefers the graphics card: fits as many layers on it as its free memory holds, and falls back to the CPU when none fit.';

  @override
  String get loadModeCpu => 'CPU only';

  @override
  String get loadModeCpuSubtitle =>
      'Runs every layer on the processor. The slowest option, but it works on any device.';

  @override
  String get loadDeviceChecking => 'Checking this device\'s hardware…';

  @override
  String get loadDeviceNone =>
      'No usable graphics acceleration found on this device.';

  @override
  String loadDeviceGpu(String name, String free, String total) {
    return '$name · $free free of $total';
  }

  @override
  String get loadDeviceGpuGeneric =>
      'Graphics acceleration is available on this device.';

  @override
  String loadAdviceTitle(String mode) {
    return 'Recommended: $mode';
  }

  @override
  String get loadAdviceNoGpu =>
      'The model can only run reliably on the CPU here.';

  @override
  String get loadAdviceGpuFits =>
      'The card\'s free memory holds the whole model, so GPU acceleration is the fastest.';

  @override
  String get loadAdvicePartialFit =>
      'The card is too small for the whole model, so the automatic plan keeps on it the layers that fit.';

  @override
  String get loadAdviceSharedMemory =>
      'The processor and graphics share memory here, so running on the card costs no extra memory.';

  @override
  String get loadAdviceGpuWeb =>
      'This browser offers WebGPU, so the model can run on the graphics card.';

  @override
  String get loadAdviceUnknownGpu =>
      'The card did not report its memory; the automatic plan fits the load when it loads.';

  @override
  String get actionUseRecommended => 'Use this';

  @override
  String get switchLoadModeBusy =>
      'A reply is being generated. Try again when it finishes.';

  @override
  String get stateReadyGpu => 'Loaded into memory · GPU acceleration';

  @override
  String get stateReadyCpuOnly => 'Loaded into memory · CPU only';

  @override
  String get settingsModels => 'Local models';

  @override
  String get settingsNoModels =>
      'No model downloaded yet. Pick one and download it.';

  @override
  String settingsModelsInstalled(int count, String size) {
    return 'Models on disk: $count · $size';
  }

  @override
  String get settingsModelsNote =>
      'Switching models releases the memory the current one holds, and the new one loads on the next translation or chat. Model files stay on this device and work offline once downloaded.';

  @override
  String get removeModelTitle => 'Delete the model file?';

  @override
  String removeModelBody(String name, String size) {
    return 'This deletes the $name model file ($size). It downloads again when you need it.';
  }

  @override
  String removeModelDone(String name) {
    return 'Deleted the $name model file';
  }

  @override
  String get switchModelBusy =>
      'A reply is being generated. Try switching models later.';

  @override
  String get modelInUse => 'In use';

  @override
  String modelApproxSize(String size) {
    return 'About $size';
  }

  @override
  String get removeModelTooltip => 'Delete the downloaded model file';

  @override
  String get stateChecking => 'Checking local files…';

  @override
  String get stateMissing => 'Not downloaded';

  @override
  String get stateVerifying => 'Verifying the file…';

  @override
  String stateDownloading(String detail) {
    return 'Downloading · $detail';
  }

  @override
  String get stateLoading => 'Loading into memory…';

  @override
  String get stateAvailable => 'Downloaded; loads on first use';

  @override
  String get stateReady => 'Loaded into memory';

  @override
  String get stateReadyCpu =>
      'Loaded into memory · Graphics memory is short, running on the CPU';

  @override
  String get stateLoadFailed => 'The model could not be loaded';

  @override
  String get stateDownloadFailed => 'The model could not be downloaded';

  @override
  String stateErrorDetail(String prefix, String error) {
    return '$prefix: $error';
  }

  @override
  String get stateUnknownError => 'Unknown error';

  @override
  String get bannerChecking => 'Checking for a local model…';

  @override
  String get bannerNoModel => 'No usable model yet';

  @override
  String bannerNoModelDetail(String name, String size) {
    return '$name · about $size. Pick one and download it in settings.';
  }

  @override
  String get bannerVerifying => 'Verifying the model…';

  @override
  String get bannerDownloading => 'Downloading the model';

  @override
  String get bannerLoading => 'Loading the model into memory…';

  @override
  String get bannerLoadFailed => 'The model could not be loaded';

  @override
  String get bannerDownloadFailed => 'The model could not be downloaded';

  @override
  String downloadRemaining(String time) {
    return '$time left';
  }

  @override
  String durationSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes min ${seconds}s';
  }

  @override
  String get translateSourceLabel => 'Source';

  @override
  String get translateInputHint => 'Text to translate…';

  @override
  String get translateAction => 'Translate';

  @override
  String get translatingLoading => 'Loading the model…';

  @override
  String get resultTranslation => 'Translation';

  @override
  String get resultDefinition => 'Dictionary entry';

  @override
  String get resultEmpty => 'The translation will appear here';

  @override
  String get translating => 'Translating…';

  @override
  String get truncatedNotice =>
      'The reply hit the length limit, so the translation may be incomplete';

  @override
  String get hintFirstLoad =>
      'The model loads into memory for the first use. One moment…';

  @override
  String get hintAutoToEnglish => 'Chinese detected: translating into English';

  @override
  String get hintAutoToEnglishWord =>
      'Chinese detected: translating into English, with a dictionary entry';

  @override
  String get hintWordEntry =>
      'One word detected: you\'ll get pronunciation, parts of speech and example pairs';

  @override
  String get hintChatBusy =>
      'A reply is being generated on the chat page. One moment.';

  @override
  String get hintFirstTranslation =>
      'The first translation loads the model, so it takes a little longer';

  @override
  String modelLoaded(String name) {
    return '$name is in memory';
  }

  @override
  String modelLoadedCpu(String name) {
    return '$name is in memory (graphics memory is short, so it runs on the CPU)';
  }

  @override
  String modelDownloaded(String name) {
    return '$name is downloaded; it loads when you translate';
  }

  @override
  String get languageMenuTooltip => 'Choose the target language';

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatEmptyTitle => 'Chat with the local model';

  @override
  String get chatEmptySubtitle =>
      'The conversation stays on this device. No network needed.';

  @override
  String get chatInputHint => 'Message the local model…';

  @override
  String get chatStopTooltip => 'Stop generating';

  @override
  String get chatCopyTooltip => 'Click to copy';

  @override
  String get chatSuggestion1 => 'Introduce yourself in one sentence';

  @override
  String get chatSuggestion2 => 'Explain machine learning in plain words';

  @override
  String get chatSuggestion3 => 'Recommend three science-fiction novels';

  @override
  String get chatSuggestion4 => 'Write a short poem about autumn';

  @override
  String get chatNotReady => 'The model is not ready';

  @override
  String get chatEmptyReply => 'The model returned nothing';

  @override
  String get dictionaryExample => 'ex.';

  @override
  String get dictionaryTranslation => 'tr.';

  @override
  String get modelSummaryQwen08b =>
      'Smallest and quickest to download; enough for everyday short sentences.';

  @override
  String get modelSummaryMinicpm1b =>
      'Stronger at this size; steadier on long sentences, context and conversation.';

  @override
  String get modelSummaryQwen2b =>
      'Clearly better at writing than the 0.8B; more room for long text and multi-turn chat.';

  @override
  String get modelSummaryHymt =>
      'Tencent Hunyuan\'s translation-only model, covering hundreds of languages with translations closer to the source; weaker at small talk.';

  @override
  String get modelSummaryMinicpm2b =>
      'The strongest all-rounder in the 2B class: long context, complex questions and code.';

  @override
  String get modelSummaryGemma =>
      'Strong multilingual ability with natural Chinese-English translation, but the largest and slowest to load.';
}
