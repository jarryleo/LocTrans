// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navTranslate => 'Traduire';

  @override
  String get navChat => 'Discussion';

  @override
  String get navSettings => 'Réglages';

  @override
  String get startupFailedTitle => 'LocTrans n\'a pas pu démarrer';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get actionDelete => 'Supprimer';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get actionRedownload => 'Retélécharger';

  @override
  String get actionDownload => 'Télécharger';

  @override
  String get actionSwitch => 'Changer';

  @override
  String get actionCopy => 'Copier';

  @override
  String get actionCopied => 'Copié';

  @override
  String get actionPaste => 'Coller';

  @override
  String get actionClear => 'Effacer';

  @override
  String get actionStop => 'Arrêter';

  @override
  String get actionSend => 'Envoyer';

  @override
  String get actionReleaseMemory => 'Libérer la mémoire';

  @override
  String get actionOpenSettings => 'Ouvrir les réglages';

  @override
  String get actionNewChat => 'Nouvelle conversation';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsAppearanceSubtitle =>
      'Choisissez les couleurs de l\'interface. Les changements s\'appliquent immédiatement.';

  @override
  String get themeFollowSystem => 'Système';

  @override
  String get themeFollowSystemSubtitle =>
      'Utiliser le mode clair ou sombre du système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeLightSubtitle => 'Toujours utiliser l\'interface claire';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeDarkSubtitle => 'Toujours utiliser l\'interface sombre';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSubtitle =>
      'Langue de l\'interface. Les changements s\'appliquent immédiatement.';

  @override
  String get languageSystem => 'Langue du système';

  @override
  String get languageSystemSubtitle =>
      'Suivre la langue définie sur cet appareil';

  @override
  String get settingsLoadMode => 'Chargement du modèle';

  @override
  String get settingsLoadModeSubtitle =>
      'Où le modèle s\'exécute en mémoire. Le changement s\'applique au prochain chargement.';

  @override
  String get loadModeAuto => 'Automatique (recommandé)';

  @override
  String get loadModeAutoSubtitle =>
      'Place sur la carte graphique autant de couches que sa mémoire libre le permet, le reste reste sur le CPU.';

  @override
  String get loadModeGpu => 'Accélération GPU';

  @override
  String get loadModeGpuSubtitle =>
      'Privilégie la carte graphique : y place autant de couches que possible et bascule sur le CPU si aucune ne tient.';

  @override
  String get loadModeCpu => 'CPU uniquement';

  @override
  String get loadModeCpuSubtitle =>
      'Exécute toutes les couches sur le processeur. L\'option la plus lente, mais elle fonctionne partout.';

  @override
  String get loadDeviceChecking => 'Vérification du matériel de cet appareil…';

  @override
  String get loadDeviceNone =>
      'Aucune accélération graphique utilisable détectée.';

  @override
  String loadDeviceGpu(String name, String free, String total) {
    return '$name · $free libres sur $total';
  }

  @override
  String get loadDeviceGpuGeneric =>
      'L\'accélération graphique est disponible sur cet appareil.';

  @override
  String loadAdviceTitle(String mode) {
    return 'Recommandé : $mode';
  }

  @override
  String get loadAdviceNoGpu =>
      'Le modèle ne peut fonctionner de façon fiable que sur le CPU ici.';

  @override
  String get loadAdviceGpuFits =>
      'La mémoire libre de la carte graphique contient tout le modèle, l\'accélération GPU est donc la plus rapide.';

  @override
  String get loadAdvicePartialFit =>
      'La carte graphique est trop petite pour tout le modèle ; le mode automatique y garde les couches qui tiennent.';

  @override
  String get loadAdviceSharedMemory =>
      'Le processeur et la carte graphique partagent la mémoire ici, l\'accélération GPU ne coûte donc pas de mémoire en plus.';

  @override
  String get loadAdviceGpuWeb =>
      'Ce navigateur propose WebGPU, le modèle peut tourner sur la carte graphique.';

  @override
  String get loadAdviceUnknownGpu =>
      'La carte graphique n\'a pas indiqué sa mémoire ; le mode automatique s\'adapte au chargement.';

  @override
  String get actionUseRecommended => 'Utiliser celle-ci';

  @override
  String get switchLoadModeBusy =>
      'Une réponse est en cours de génération. Réessayez à la fin.';

  @override
  String get stateReadyGpu => 'Chargé en mémoire · accélération GPU';

  @override
  String get stateReadyCpuOnly => 'Chargé en mémoire · CPU uniquement';

  @override
  String get settingsModels => 'Modèles locaux';

  @override
  String get settingsNoModels =>
      'Aucun modèle téléchargé pour l\'instant. Choisissez-en un et téléchargez-le.';

  @override
  String settingsModelsInstalled(int count, String size) {
    return 'Modèles téléchargés : $count · $size';
  }

  @override
  String get settingsModelsNote =>
      'Changer de modèle libère d\'abord la mémoire du modèle actuel ; le nouveau se charge à la prochaine traduction ou conversation. Les fichiers restent sur cet appareil et fonctionnent hors ligne une fois téléchargés.';

  @override
  String get removeModelTitle => 'Supprimer le fichier du modèle ?';

  @override
  String removeModelBody(String name, String size) {
    return 'Le fichier du modèle $name ($size) sera supprimé. Il sera retéléchargé si nécessaire.';
  }

  @override
  String removeModelDone(String name) {
    return 'Fichier du modèle $name supprimé';
  }

  @override
  String get switchModelBusy =>
      'Une réponse est en cours de génération. Réessayez de changer de modèle plus tard.';

  @override
  String get modelInUse => 'Utilisé';

  @override
  String modelApproxSize(String size) {
    return 'Environ $size';
  }

  @override
  String get removeModelTooltip => 'Supprimer le fichier du modèle téléchargé';

  @override
  String get stateChecking => 'Vérification des fichiers locaux…';

  @override
  String get stateMissing => 'Non téléchargé';

  @override
  String get stateVerifying => 'Vérification de l\'intégrité du fichier…';

  @override
  String stateDownloading(String detail) {
    return 'Téléchargement · $detail';
  }

  @override
  String get stateLoading => 'Chargement en mémoire…';

  @override
  String get stateAvailable => 'Téléchargé ; chargé à la première utilisation';

  @override
  String get stateReady => 'Chargé en mémoire';

  @override
  String get stateReadyCpu =>
      'Chargé en mémoire · Mémoire graphique insuffisante, exécution sur le CPU';

  @override
  String get stateLoadFailed => 'Impossible de charger le modèle';

  @override
  String get stateDownloadFailed => 'Impossible de télécharger le modèle';

  @override
  String stateErrorDetail(String prefix, String error) {
    return '$prefix : $error';
  }

  @override
  String get stateUnknownError => 'Erreur inconnue';

  @override
  String get bannerChecking => 'Recherche d\'un modèle local…';

  @override
  String get bannerNoModel => 'Aucun modèle utilisable pour l\'instant';

  @override
  String bannerNoModelDetail(String name, String size) {
    return '$name · environ $size. Choisissez-le et téléchargez-le dans les réglages.';
  }

  @override
  String get bannerVerifying => 'Vérification du modèle…';

  @override
  String get bannerDownloading => 'Téléchargement du modèle';

  @override
  String get bannerLoading => 'Chargement du modèle en mémoire…';

  @override
  String get bannerLoadFailed => 'Impossible de charger le modèle';

  @override
  String get bannerDownloadFailed => 'Impossible de télécharger le modèle';

  @override
  String downloadRemaining(String time) {
    return '$time restantes';
  }

  @override
  String durationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String get translateSourceLabel => 'Source';

  @override
  String get translateInputHint => 'Texte à traduire…';

  @override
  String get translateAction => 'Traduire';

  @override
  String get translatingLoading => 'Chargement du modèle…';

  @override
  String get resultTranslation => 'Traduction';

  @override
  String get resultDefinition => 'Entrée de dictionnaire';

  @override
  String get resultEmpty => 'La traduction apparaîtra ici';

  @override
  String get translating => 'Traduction en cours…';

  @override
  String get truncatedNotice =>
      'La sortie a atteint la limite de longueur ; la traduction peut être incomplète';

  @override
  String get hintFirstLoad =>
      'Le modèle se charge en mémoire à la première utilisation. Un instant…';

  @override
  String get hintAutoToEnglish =>
      'Chinois détecté : traduction vers l\'anglais';

  @override
  String get hintAutoToEnglishWord =>
      'Chinois détecté : traduction vers l\'anglais, avec entrée de dictionnaire';

  @override
  String get hintWordEntry =>
      'Un seul mot détecté : prononciation, catégories grammaticales et exemples bilingues';

  @override
  String get hintChatBusy =>
      'Une réponse est en cours de génération dans la discussion. Un instant.';

  @override
  String get hintFirstTranslation =>
      'La première traduction charge le modèle, cela prend un peu plus de temps';

  @override
  String modelLoaded(String name) {
    return '$name est en mémoire';
  }

  @override
  String modelLoadedCpu(String name) {
    return '$name est en mémoire (mémoire graphique insuffisante, exécution sur le CPU)';
  }

  @override
  String modelDownloaded(String name) {
    return '$name est téléchargé ; il se charge au moment de traduire';
  }

  @override
  String get languageMenuTooltip => 'Choisir la langue cible';

  @override
  String get chatTitle => 'Discussion';

  @override
  String get chatEmptyTitle => 'Discutez avec le modèle local';

  @override
  String get chatEmptySubtitle =>
      'La conversation reste sur cet appareil. Aucune connexion nécessaire.';

  @override
  String get chatInputHint => 'Envoyer un message au modèle local…';

  @override
  String get chatStopTooltip => 'Arrêter la génération';

  @override
  String get chatCopyTooltip => 'Cliquer pour copier';

  @override
  String get chatSuggestion1 => 'Présente-toi en une phrase';

  @override
  String get chatSuggestion2 =>
      'Explique l\'apprentissage automatique simplement';

  @override
  String get chatSuggestion3 => 'Recommande trois romans de science-fiction';

  @override
  String get chatSuggestion4 => 'Écris un court poème sur l\'automne';

  @override
  String get chatNotReady => 'Le modèle n\'est pas prêt';

  @override
  String get chatEmptyReply => 'Le modèle n\'a rien renvoyé';

  @override
  String get dictionaryExample => 'ex.';

  @override
  String get dictionaryTranslation => 'trad.';

  @override
  String get modelSummaryQwen08b =>
      'Le plus petit et le plus rapide à télécharger ; suffisant pour les phrases courtes du quotidien.';

  @override
  String get modelSummaryMinicpm1b =>
      'Plus capable pour cette taille ; plus stable sur les phrases longues, le contexte et la conversation.';

  @override
  String get modelSummaryQwen2b =>
      'Nettement meilleur à l\'écrit que le 0.8B ; plus de marge pour les textes longs et les conversations à plusieurs tours.';

  @override
  String get modelSummaryHymt =>
      'Modèle dédié à la traduction de Tencent Hunyuan, couvrant des centaines de langues avec des traductions plus proches de l\'original ; moins à l\'aise en conversation.';

  @override
  String get modelSummaryMinicpm2b =>
      'Le plus complet de la classe 2B : contexte long, questions complexes et code.';

  @override
  String get modelSummaryGemma =>
      'Forte capacité multilingue et traduction chinois-anglais naturelle, mais le plus volumineux et le plus lent à charger.';
}
