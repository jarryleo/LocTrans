import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('ru'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @navTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get navTranslate;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @startupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'LocTrans could not start'**
  String get startupFailedTitle;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionRedownload.
  ///
  /// In en, this message translates to:
  /// **'Download again'**
  String get actionRedownload;

  /// No description provided for @actionDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get actionDownload;

  /// No description provided for @actionSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get actionSwitch;

  /// No description provided for @actionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// No description provided for @actionCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get actionCopied;

  /// No description provided for @actionPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get actionPaste;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @actionStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get actionStop;

  /// No description provided for @actionSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get actionSend;

  /// No description provided for @actionReleaseMemory.
  ///
  /// In en, this message translates to:
  /// **'Free memory'**
  String get actionReleaseMemory;

  /// No description provided for @actionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get actionOpenSettings;

  /// No description provided for @actionNewChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get actionNewChat;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the interface colours. Changes apply immediately.'**
  String get settingsAppearanceSubtitle;

  /// No description provided for @themeFollowSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeFollowSystem;

  /// No description provided for @themeFollowSystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Match the system\'s light or dark setting'**
  String get themeFollowSystemSubtitle;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeLightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Always use the light interface'**
  String get themeLightSubtitle;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeDarkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Always use the dark interface'**
  String get themeDarkSubtitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Interface language. Changes apply immediately.'**
  String get settingsLanguageSubtitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get languageSystem;

  /// No description provided for @languageSystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Follow the language set on this device'**
  String get languageSystemSubtitle;

  /// No description provided for @settingsLoadMode.
  ///
  /// In en, this message translates to:
  /// **'Model loading'**
  String get settingsLoadMode;

  /// No description provided for @settingsLoadModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where the model runs in memory. A change applies the next time the model loads.'**
  String get settingsLoadModeSubtitle;

  /// No description provided for @loadModeAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic (recommended)'**
  String get loadModeAuto;

  /// No description provided for @loadModeAutoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Puts as many layers on the graphics card as its free memory holds, and keeps the rest on the CPU.'**
  String get loadModeAutoSubtitle;

  /// No description provided for @loadModeGpu.
  ///
  /// In en, this message translates to:
  /// **'GPU acceleration'**
  String get loadModeGpu;

  /// No description provided for @loadModeGpuSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prefers the graphics card: fits as many layers on it as its free memory holds, and falls back to the CPU when none fit.'**
  String get loadModeGpuSubtitle;

  /// No description provided for @loadModeCpu.
  ///
  /// In en, this message translates to:
  /// **'CPU only'**
  String get loadModeCpu;

  /// No description provided for @loadModeCpuSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Runs every layer on the processor. The slowest option, but it works on any device.'**
  String get loadModeCpuSubtitle;

  /// No description provided for @loadDeviceChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking this device\'s hardware…'**
  String get loadDeviceChecking;

  /// No description provided for @loadDeviceNone.
  ///
  /// In en, this message translates to:
  /// **'No usable graphics acceleration found on this device.'**
  String get loadDeviceNone;

  /// No description provided for @loadDeviceGpu.
  ///
  /// In en, this message translates to:
  /// **'{name} · {free} free of {total}'**
  String loadDeviceGpu(String name, String free, String total);

  /// No description provided for @loadDeviceGpuGeneric.
  ///
  /// In en, this message translates to:
  /// **'Graphics acceleration is available on this device.'**
  String get loadDeviceGpuGeneric;

  /// No description provided for @loadAdviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended: {mode}'**
  String loadAdviceTitle(String mode);

  /// No description provided for @loadAdviceNoGpu.
  ///
  /// In en, this message translates to:
  /// **'The model can only run reliably on the CPU here.'**
  String get loadAdviceNoGpu;

  /// No description provided for @loadAdviceGpuFits.
  ///
  /// In en, this message translates to:
  /// **'The card\'s free memory holds the whole model, so GPU acceleration is the fastest.'**
  String get loadAdviceGpuFits;

  /// No description provided for @loadAdvicePartialFit.
  ///
  /// In en, this message translates to:
  /// **'The card is too small for the whole model, so the automatic plan keeps on it the layers that fit.'**
  String get loadAdvicePartialFit;

  /// No description provided for @loadAdviceSharedMemory.
  ///
  /// In en, this message translates to:
  /// **'The processor and graphics share memory here, so running on the card costs no extra memory.'**
  String get loadAdviceSharedMemory;

  /// No description provided for @loadAdviceGpuWeb.
  ///
  /// In en, this message translates to:
  /// **'This browser offers WebGPU, so the model can run on the graphics card.'**
  String get loadAdviceGpuWeb;

  /// No description provided for @loadAdviceUnknownGpu.
  ///
  /// In en, this message translates to:
  /// **'The card did not report its memory; the automatic plan fits the load when it loads.'**
  String get loadAdviceUnknownGpu;

  /// No description provided for @actionUseRecommended.
  ///
  /// In en, this message translates to:
  /// **'Use this'**
  String get actionUseRecommended;

  /// No description provided for @switchLoadModeBusy.
  ///
  /// In en, this message translates to:
  /// **'A reply is being generated. Try again when it finishes.'**
  String get switchLoadModeBusy;

  /// No description provided for @stateReadyGpu.
  ///
  /// In en, this message translates to:
  /// **'Loaded into memory · GPU acceleration'**
  String get stateReadyGpu;

  /// No description provided for @stateReadyCpuOnly.
  ///
  /// In en, this message translates to:
  /// **'Loaded into memory · CPU only'**
  String get stateReadyCpuOnly;

  /// No description provided for @settingsModels.
  ///
  /// In en, this message translates to:
  /// **'Local models'**
  String get settingsModels;

  /// No description provided for @settingsNoModels.
  ///
  /// In en, this message translates to:
  /// **'No model downloaded yet. Pick one and download it.'**
  String get settingsNoModels;

  /// No description provided for @settingsModelsInstalled.
  ///
  /// In en, this message translates to:
  /// **'Models on disk: {count} · {size}'**
  String settingsModelsInstalled(int count, String size);

  /// No description provided for @settingsModelsNote.
  ///
  /// In en, this message translates to:
  /// **'Switching models releases the memory the current one holds, and the new one loads on the next translation or chat. Model files stay on this device and work offline once downloaded.'**
  String get settingsModelsNote;

  /// No description provided for @removeModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the model file?'**
  String get removeModelTitle;

  /// No description provided for @removeModelBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes the {name} model file ({size}). It downloads again when you need it.'**
  String removeModelBody(String name, String size);

  /// No description provided for @removeModelDone.
  ///
  /// In en, this message translates to:
  /// **'Deleted the {name} model file'**
  String removeModelDone(String name);

  /// No description provided for @switchModelBusy.
  ///
  /// In en, this message translates to:
  /// **'A reply is being generated. Try switching models later.'**
  String get switchModelBusy;

  /// No description provided for @modelInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get modelInUse;

  /// No description provided for @modelApproxSize.
  ///
  /// In en, this message translates to:
  /// **'About {size}'**
  String modelApproxSize(String size);

  /// No description provided for @removeModelTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete the downloaded model file'**
  String get removeModelTooltip;

  /// No description provided for @stateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking local files…'**
  String get stateChecking;

  /// No description provided for @stateMissing.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get stateMissing;

  /// No description provided for @stateVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying the file…'**
  String get stateVerifying;

  /// No description provided for @stateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading · {detail}'**
  String stateDownloading(String detail);

  /// No description provided for @stateLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading into memory…'**
  String get stateLoading;

  /// No description provided for @stateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Downloaded; loads on first use'**
  String get stateAvailable;

  /// No description provided for @stateReady.
  ///
  /// In en, this message translates to:
  /// **'Loaded into memory'**
  String get stateReady;

  /// No description provided for @stateReadyCpu.
  ///
  /// In en, this message translates to:
  /// **'Loaded into memory · Graphics memory is short, running on the CPU'**
  String get stateReadyCpu;

  /// No description provided for @stateLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The model could not be loaded'**
  String get stateLoadFailed;

  /// No description provided for @stateDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The model could not be downloaded'**
  String get stateDownloadFailed;

  /// No description provided for @stateErrorDetail.
  ///
  /// In en, this message translates to:
  /// **'{prefix}: {error}'**
  String stateErrorDetail(String prefix, String error);

  /// No description provided for @stateUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get stateUnknownError;

  /// No description provided for @bannerChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for a local model…'**
  String get bannerChecking;

  /// No description provided for @bannerNoModel.
  ///
  /// In en, this message translates to:
  /// **'No usable model yet'**
  String get bannerNoModel;

  /// No description provided for @bannerNoModelDetail.
  ///
  /// In en, this message translates to:
  /// **'{name} · about {size}. Pick one and download it in settings.'**
  String bannerNoModelDetail(String name, String size);

  /// No description provided for @bannerVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying the model…'**
  String get bannerVerifying;

  /// No description provided for @bannerDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading the model'**
  String get bannerDownloading;

  /// No description provided for @bannerLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the model into memory…'**
  String get bannerLoading;

  /// No description provided for @bannerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The model could not be loaded'**
  String get bannerLoadFailed;

  /// No description provided for @bannerDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The model could not be downloaded'**
  String get bannerDownloadFailed;

  /// No description provided for @downloadRemaining.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String downloadRemaining(String time);

  /// No description provided for @durationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String durationSeconds(int seconds);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationMinutesSeconds.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min {seconds}s'**
  String durationMinutesSeconds(int minutes, int seconds);

  /// No description provided for @translateSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get translateSourceLabel;

  /// No description provided for @translateInputHint.
  ///
  /// In en, this message translates to:
  /// **'Text to translate…'**
  String get translateInputHint;

  /// No description provided for @translateAction.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translateAction;

  /// No description provided for @translatingLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the model…'**
  String get translatingLoading;

  /// No description provided for @resultTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get resultTranslation;

  /// No description provided for @resultDefinition.
  ///
  /// In en, this message translates to:
  /// **'Dictionary entry'**
  String get resultDefinition;

  /// No description provided for @resultEmpty.
  ///
  /// In en, this message translates to:
  /// **'The translation will appear here'**
  String get resultEmpty;

  /// No description provided for @translating.
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get translating;

  /// No description provided for @truncatedNotice.
  ///
  /// In en, this message translates to:
  /// **'The reply hit the length limit, so the translation may be incomplete'**
  String get truncatedNotice;

  /// No description provided for @hintFirstLoad.
  ///
  /// In en, this message translates to:
  /// **'The model loads into memory for the first use. One moment…'**
  String get hintFirstLoad;

  /// No description provided for @hintAutoToEnglish.
  ///
  /// In en, this message translates to:
  /// **'Chinese detected: translating into English'**
  String get hintAutoToEnglish;

  /// No description provided for @hintAutoToEnglishWord.
  ///
  /// In en, this message translates to:
  /// **'Chinese detected: translating into English, with a dictionary entry'**
  String get hintAutoToEnglishWord;

  /// No description provided for @hintWordEntry.
  ///
  /// In en, this message translates to:
  /// **'One word detected: you\'ll get pronunciation, parts of speech and example pairs'**
  String get hintWordEntry;

  /// No description provided for @hintChatBusy.
  ///
  /// In en, this message translates to:
  /// **'A reply is being generated on the chat page. One moment.'**
  String get hintChatBusy;

  /// No description provided for @hintFirstTranslation.
  ///
  /// In en, this message translates to:
  /// **'The first translation loads the model, so it takes a little longer'**
  String get hintFirstTranslation;

  /// No description provided for @modelLoaded.
  ///
  /// In en, this message translates to:
  /// **'{name} is in memory'**
  String modelLoaded(String name);

  /// No description provided for @modelLoadedCpu.
  ///
  /// In en, this message translates to:
  /// **'{name} is in memory (graphics memory is short, so it runs on the CPU)'**
  String modelLoadedCpu(String name);

  /// No description provided for @modelDownloaded.
  ///
  /// In en, this message translates to:
  /// **'{name} is downloaded; it loads when you translate'**
  String modelDownloaded(String name);

  /// No description provided for @languageMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Choose the target language'**
  String get languageMenuTooltip;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @chatEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat with the local model'**
  String get chatEmptyTitle;

  /// No description provided for @chatEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'The conversation stays on this device. No network needed.'**
  String get chatEmptySubtitle;

  /// No description provided for @chatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Message the local model…'**
  String get chatInputHint;

  /// No description provided for @chatStopTooltip.
  ///
  /// In en, this message translates to:
  /// **'Stop generating'**
  String get chatStopTooltip;

  /// No description provided for @chatCopyTooltip.
  ///
  /// In en, this message translates to:
  /// **'Click to copy'**
  String get chatCopyTooltip;

  /// No description provided for @chatSuggestion1.
  ///
  /// In en, this message translates to:
  /// **'Introduce yourself in one sentence'**
  String get chatSuggestion1;

  /// No description provided for @chatSuggestion2.
  ///
  /// In en, this message translates to:
  /// **'Explain machine learning in plain words'**
  String get chatSuggestion2;

  /// No description provided for @chatSuggestion3.
  ///
  /// In en, this message translates to:
  /// **'Recommend three science-fiction novels'**
  String get chatSuggestion3;

  /// No description provided for @chatSuggestion4.
  ///
  /// In en, this message translates to:
  /// **'Write a short poem about autumn'**
  String get chatSuggestion4;

  /// No description provided for @chatNotReady.
  ///
  /// In en, this message translates to:
  /// **'The model is not ready'**
  String get chatNotReady;

  /// No description provided for @chatEmptyReply.
  ///
  /// In en, this message translates to:
  /// **'The model returned nothing'**
  String get chatEmptyReply;

  /// No description provided for @dictionaryExample.
  ///
  /// In en, this message translates to:
  /// **'ex.'**
  String get dictionaryExample;

  /// No description provided for @dictionaryTranslation.
  ///
  /// In en, this message translates to:
  /// **'tr.'**
  String get dictionaryTranslation;

  /// No description provided for @modelSummaryQwen08b.
  ///
  /// In en, this message translates to:
  /// **'Smallest and quickest to download; enough for everyday short sentences.'**
  String get modelSummaryQwen08b;

  /// No description provided for @modelSummaryMinicpm1b.
  ///
  /// In en, this message translates to:
  /// **'Stronger at this size; steadier on long sentences, context and conversation.'**
  String get modelSummaryMinicpm1b;

  /// No description provided for @modelSummaryQwen2b.
  ///
  /// In en, this message translates to:
  /// **'Clearly better at writing than the 0.8B; more room for long text and multi-turn chat.'**
  String get modelSummaryQwen2b;

  /// No description provided for @modelSummaryHymt.
  ///
  /// In en, this message translates to:
  /// **'Tencent Hunyuan\'s translation-only model, covering hundreds of languages with translations closer to the source; weaker at small talk.'**
  String get modelSummaryHymt;

  /// No description provided for @modelSummaryMinicpm2b.
  ///
  /// In en, this message translates to:
  /// **'The strongest all-rounder in the 2B class: long context, complex questions and code.'**
  String get modelSummaryMinicpm2b;

  /// No description provided for @modelSummaryGemma.
  ///
  /// In en, this message translates to:
  /// **'Strong multilingual ability with natural Chinese-English translation, but the largest and slowest to load.'**
  String get modelSummaryGemma;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'ja',
    'ko',
    'pt',
    'ru',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
