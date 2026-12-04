// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get navTranslate => 'Übersetzen';

  @override
  String get navChat => 'Chat';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get startupFailedTitle => 'LocTrans konnte nicht gestartet werden';

  @override
  String get actionCancel => 'Abbrechen';

  @override
  String get actionDelete => 'Löschen';

  @override
  String get actionRetry => 'Wiederholen';

  @override
  String get actionRedownload => 'Erneut herunterladen';

  @override
  String get actionDownload => 'Herunterladen';

  @override
  String get actionSwitch => 'Wechseln';

  @override
  String get actionCopy => 'Kopieren';

  @override
  String get actionCopied => 'Kopiert';

  @override
  String get actionPaste => 'Einfügen';

  @override
  String get actionClear => 'Leeren';

  @override
  String get actionStop => 'Stoppen';

  @override
  String get actionSend => 'Senden';

  @override
  String get actionReleaseMemory => 'Speicher freigeben';

  @override
  String get actionOpenSettings => 'Einstellungen öffnen';

  @override
  String get actionNewChat => 'Neuer Chat';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get settingsAppearanceSubtitle =>
      'Farbschema der Oberfläche wählen. Änderungen wirken sofort.';

  @override
  String get themeFollowSystem => 'System';

  @override
  String get themeFollowSystemSubtitle =>
      'Helles oder dunkles Systemdesign übernehmen';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeLightSubtitle => 'Immer die helle Oberfläche verwenden';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeDarkSubtitle => 'Immer die dunkle Oberfläche verwenden';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageSubtitle =>
      'Sprache der Oberfläche. Änderungen wirken sofort.';

  @override
  String get languageSystem => 'Systemsprache';

  @override
  String get languageSystemSubtitle =>
      'Der auf diesem Gerät eingestellten Sprache folgen';

  @override
  String get settingsLoadMode => 'Modell laden';

  @override
  String get settingsLoadModeSubtitle =>
      'Wo das Modell im Speicher läuft. Die Änderung greift beim nächsten Laden.';

  @override
  String get loadModeAuto => 'Automatisch (empfohlen)';

  @override
  String get loadModeAutoSubtitle =>
      'Legt so viele Schichten auf die Grafikkarte, wie in den freien Speicher passen; der Rest bleibt auf der CPU.';

  @override
  String get loadModeGpu => 'GPU-Beschleunigung';

  @override
  String get loadModeGpuSubtitle =>
      'Bevorzugt die Grafikkarte: legt so viele Schichten darauf, wie in den freien Speicher passen, und weicht auf die CPU aus, wenn keine passt.';

  @override
  String get loadModeCpu => 'Nur CPU';

  @override
  String get loadModeCpuSubtitle =>
      'Führt jede Schicht auf dem Prozessor aus. Am langsamsten, funktioniert aber überall.';

  @override
  String get loadDeviceChecking => 'Hardware dieses Geräts wird geprüft…';

  @override
  String get loadDeviceNone => 'Keine nutzbare Grafikbeschleunigung gefunden.';

  @override
  String loadDeviceGpu(String name, String free, String total) {
    return '$name · $free frei von $total';
  }

  @override
  String get loadDeviceGpuGeneric =>
      'Grafikbeschleunigung ist auf diesem Gerät verfügbar.';

  @override
  String loadAdviceTitle(String mode) {
    return 'Empfehlung: $mode';
  }

  @override
  String get loadAdviceNoGpu =>
      'Das Modell läuft hier nur zuverlässig auf der CPU.';

  @override
  String get loadAdviceGpuFits =>
      'Der freie Grafikspeicher fasst das ganze Modell, GPU-Beschleunigung ist daher am schnellsten.';

  @override
  String get loadAdvicePartialFit =>
      'Der Grafikspeicher ist zu klein für das ganze Modell; der automatische Plan legt so viele Schichten wie möglich darauf.';

  @override
  String get loadAdviceSharedMemory =>
      'Prozessor und Grafik teilen sich hier den Speicher, GPU-Beschleunigung kostet also keinen zusätzlichen Speicher.';

  @override
  String get loadAdviceGpuWeb =>
      'Dieser Browser bietet WebGPU, das Modell kann auf der Grafikkarte laufen.';

  @override
  String get loadAdviceUnknownGpu =>
      'Die Grafikkarte meldet ihren Speicher nicht; der automatische Plan passt die Last beim Laden an.';

  @override
  String get actionUseRecommended => 'Übernehmen';

  @override
  String get switchLoadModeBusy =>
      'Eine Antwort wird erzeugt. Versuche es danach erneut.';

  @override
  String get stateReadyGpu => 'Im Speicher geladen · GPU-Beschleunigung';

  @override
  String get stateReadyCpuOnly => 'Im Speicher geladen · nur CPU';

  @override
  String get settingsModels => 'Lokale Modelle';

  @override
  String get settingsNoModels =>
      'Noch kein Modell heruntergeladen. Wähle eines aus und lade es herunter.';

  @override
  String settingsModelsInstalled(int count, String size) {
    return 'Heruntergeladene Modelle: $count · $size';
  }

  @override
  String get settingsModelsNote =>
      'Beim Modellwechsel wird zuerst der Speicher des aktuellen Modells freigegeben; das neue wird bei der nächsten Übersetzung oder Unterhaltung geladen. Die Dateien bleiben auf diesem Gerät und funktionieren nach dem Download offline.';

  @override
  String get removeModelTitle => 'Modelldatei löschen?';

  @override
  String removeModelBody(String name, String size) {
    return 'Die Modelldatei von $name ($size) wird gelöscht. Bei Bedarf wird sie erneut heruntergeladen.';
  }

  @override
  String removeModelDone(String name) {
    return 'Modelldatei von $name gelöscht';
  }

  @override
  String get switchModelBusy =>
      'Es wird gerade eine Antwort erzeugt. Versuche den Modellwechsel später.';

  @override
  String get modelInUse => 'In Verwendung';

  @override
  String modelApproxSize(String size) {
    return 'Etwa $size';
  }

  @override
  String get removeModelTooltip => 'Heruntergeladene Modelldatei löschen';

  @override
  String get stateChecking => 'Lokale Dateien werden geprüft…';

  @override
  String get stateMissing => 'Nicht heruntergeladen';

  @override
  String get stateVerifying => 'Dateiintegrität wird geprüft…';

  @override
  String stateDownloading(String detail) {
    return 'Wird heruntergeladen · $detail';
  }

  @override
  String get stateLoading => 'Wird in den Speicher geladen…';

  @override
  String get stateAvailable =>
      'Heruntergeladen; wird beim ersten Einsatz geladen';

  @override
  String get stateReady => 'In den Speicher geladen';

  @override
  String get stateReadyCpu =>
      'In den Speicher geladen · Grafikspeicher zu klein, läuft auf der CPU';

  @override
  String get stateLoadFailed => 'Modell konnte nicht geladen werden';

  @override
  String get stateDownloadFailed =>
      'Modell konnte nicht heruntergeladen werden';

  @override
  String stateErrorDetail(String prefix, String error) {
    return '$prefix: $error';
  }

  @override
  String get stateUnknownError => 'Unbekannter Fehler';

  @override
  String get bannerChecking => 'Lokales Modell wird gesucht…';

  @override
  String get bannerNoModel => 'Noch kein nutzbares Modell';

  @override
  String bannerNoModelDetail(String name, String size) {
    return '$name · etwa $size. Wähle es in den Einstellungen und lade es herunter.';
  }

  @override
  String get bannerVerifying => 'Modell wird geprüft…';

  @override
  String get bannerDownloading => 'Modell wird heruntergeladen';

  @override
  String get bannerLoading => 'Modell wird in den Speicher geladen…';

  @override
  String get bannerLoadFailed => 'Modell konnte nicht geladen werden';

  @override
  String get bannerDownloadFailed =>
      'Modell konnte nicht heruntergeladen werden';

  @override
  String downloadRemaining(String time) {
    return 'Noch $time';
  }

  @override
  String durationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes Min. $seconds s';
  }

  @override
  String get translateSourceLabel => 'Quelle';

  @override
  String get translateInputHint => 'Zu übersetzender Text…';

  @override
  String get translateAction => 'Übersetzen';

  @override
  String get translatingLoading => 'Modell wird geladen…';

  @override
  String get resultTranslation => 'Übersetzung';

  @override
  String get resultDefinition => 'Wörterbucheintrag';

  @override
  String get resultEmpty => 'Die Übersetzung erscheint hier';

  @override
  String get translating => 'Wird übersetzt…';

  @override
  String get truncatedNotice =>
      'Die Ausgabe hat das Längenlimit erreicht; die Übersetzung ist eventuell unvollständig';

  @override
  String get hintFirstLoad =>
      'Das Modell wird beim ersten Einsatz in den Speicher geladen. Einen Moment…';

  @override
  String get hintAutoToEnglish =>
      'Chinesisch erkannt: wird ins Englische übersetzt';

  @override
  String get hintAutoToEnglishWord =>
      'Chinesisch erkannt: wird ins Englische übersetzt, mit Wörterbucheintrag';

  @override
  String get hintWordEntry =>
      'Ein einzelnes Wort erkannt: Aussprache, Wortarten und zweisprachige Beispiele';

  @override
  String get hintChatBusy =>
      'Im Chat wird gerade eine Antwort erzeugt. Einen Moment.';

  @override
  String get hintFirstTranslation =>
      'Die erste Übersetzung lädt das Modell und dauert etwas länger';

  @override
  String modelLoaded(String name) {
    return '$name ist im Speicher';
  }

  @override
  String modelLoadedCpu(String name) {
    return '$name ist im Speicher (Grafikspeicher zu klein, läuft auf der CPU)';
  }

  @override
  String modelDownloaded(String name) {
    return '$name ist heruntergeladen; wird beim Übersetzen geladen';
  }

  @override
  String get languageMenuTooltip => 'Zielsprache wählen';

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatEmptyTitle => 'Sprich mit dem lokalen Modell';

  @override
  String get chatEmptySubtitle =>
      'Die Unterhaltung bleibt auf diesem Gerät. Keine Verbindung nötig.';

  @override
  String get chatInputHint => 'Nachricht an das lokale Modell…';

  @override
  String get chatStopTooltip => 'Generierung stoppen';

  @override
  String get chatCopyTooltip => 'Zum Kopieren klicken';

  @override
  String get chatSuggestion1 => 'Stell dich in einem Satz vor';

  @override
  String get chatSuggestion2 =>
      'Erkläre maschinelles Lernen in einfachen Worten';

  @override
  String get chatSuggestion3 => 'Empfiehl drei Science-Fiction-Romane';

  @override
  String get chatSuggestion4 => 'Schreib ein kurzes Gedicht über den Herbst';

  @override
  String get chatNotReady => 'Das Modell ist nicht bereit';

  @override
  String get chatEmptyReply => 'Das Modell hat nichts zurückgegeben';

  @override
  String get dictionaryExample => 'Bsp.';

  @override
  String get dictionaryTranslation => 'Übers.';

  @override
  String get modelSummaryQwen08b =>
      'Am kleinsten und am schnellsten heruntergeladen; reicht für kurze Alltagssätze.';

  @override
  String get modelSummaryMinicpm1b =>
      'In dieser Größe leistungsfähiger; stabiler bei langen Sätzen, Kontext und Unterhaltung.';

  @override
  String get modelSummaryQwen2b =>
      'Deutlich schreibstärker als das 0.8B; mehr Raum für lange Texte und mehrstufige Gespräche.';

  @override
  String get modelSummaryHymt =>
      'Tencent Hunyuans reines Übersetzungsmodell für Hunderte Sprachen mit quellennäheren Übersetzungen; schwächer im Plaudern.';

  @override
  String get modelSummaryMinicpm2b =>
      'Der stärkste Allrounder der 2B-Klasse: langer Kontext, komplexe Fragen und Code.';

  @override
  String get modelSummaryGemma =>
      'Starke Mehrsprachigkeit und natürliche Chinesisch-Englisch-Übersetzung, aber am größten und am langsamsten beim Laden.';
}
