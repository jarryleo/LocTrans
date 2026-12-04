// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get navTranslate => 'Traducir';

  @override
  String get navChat => 'Chat';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get startupFailedTitle => 'LocTrans no pudo iniciarse';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionDelete => 'Eliminar';

  @override
  String get actionRetry => 'Reintentar';

  @override
  String get actionRedownload => 'Volver a descargar';

  @override
  String get actionDownload => 'Descargar';

  @override
  String get actionSwitch => 'Cambiar';

  @override
  String get actionCopy => 'Copiar';

  @override
  String get actionCopied => 'Copiado';

  @override
  String get actionPaste => 'Pegar';

  @override
  String get actionClear => 'Limpiar';

  @override
  String get actionStop => 'Detener';

  @override
  String get actionSend => 'Enviar';

  @override
  String get actionReleaseMemory => 'Liberar memoria';

  @override
  String get actionOpenSettings => 'Abrir ajustes';

  @override
  String get actionNewChat => 'Nueva conversación';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsAppearanceSubtitle =>
      'Elige los colores de la interfaz. Los cambios se aplican al instante.';

  @override
  String get themeFollowSystem => 'Sistema';

  @override
  String get themeFollowSystemSubtitle =>
      'Usar el modo claro u oscuro del sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeLightSubtitle => 'Usar siempre la interfaz clara';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeDarkSubtitle => 'Usar siempre la interfaz oscura';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSubtitle =>
      'Idioma de la interfaz. Los cambios se aplican al instante.';

  @override
  String get languageSystem => 'Idioma del sistema';

  @override
  String get languageSystemSubtitle =>
      'Seguir el idioma configurado en este dispositivo';

  @override
  String get settingsLoadMode => 'Carga del modelo';

  @override
  String get settingsLoadModeSubtitle =>
      'Dónde se ejecuta el modelo en memoria. El cambio se aplica la próxima vez que se cargue.';

  @override
  String get loadModeAuto => 'Automático (recomendado)';

  @override
  String get loadModeAutoSubtitle =>
      'Coloca en la tarjeta gráfica tantas capas como quepan en su memoria libre y deja el resto en la CPU.';

  @override
  String get loadModeGpu => 'Aceleración GPU';

  @override
  String get loadModeGpuSubtitle =>
      'Prefiere la tarjeta gráfica: coloca en ella tantas capas como quepan y recurre a la CPU cuando no cabe ninguna.';

  @override
  String get loadModeCpu => 'Solo CPU';

  @override
  String get loadModeCpuSubtitle =>
      'Ejecuta todas las capas en el procesador. La opción más lenta, pero funciona en cualquier equipo.';

  @override
  String get loadDeviceChecking =>
      'Comprobando el hardware de este dispositivo…';

  @override
  String get loadDeviceNone => 'No se encontró aceleración gráfica utilizable.';

  @override
  String loadDeviceGpu(String name, String free, String total) {
    return '$name · $free libres de $total';
  }

  @override
  String get loadDeviceGpuGeneric =>
      'Este dispositivo tiene aceleración gráfica disponible.';

  @override
  String loadAdviceTitle(String mode) {
    return 'Recomendado: $mode';
  }

  @override
  String get loadAdviceNoGpu =>
      'El modelo solo puede ejecutarse de forma fiable en la CPU.';

  @override
  String get loadAdviceGpuFits =>
      'La memoria libre de la tarjeta admite todo el modelo, así que la aceleración GPU es lo más rápido.';

  @override
  String get loadAdvicePartialFit =>
      'La tarjeta gráfica es demasiado pequeña para todo el modelo; el plan automático mantiene en ella las capas que caben.';

  @override
  String get loadAdviceSharedMemory =>
      'El procesador y la gráfica comparten memoria aquí, así que la aceleración GPU no ocupa memoria extra.';

  @override
  String get loadAdviceGpuWeb =>
      'Este navegador ofrece WebGPU, el modelo puede ejecutarse en la tarjeta gráfica.';

  @override
  String get loadAdviceUnknownGpu =>
      'La tarjeta gráfica no informó su memoria; el plan automático se ajusta al cargar.';

  @override
  String get actionUseRecommended => 'Usar esta';

  @override
  String get switchLoadModeBusy =>
      'Se está generando una respuesta. Inténtalo al terminar.';

  @override
  String get stateReadyGpu => 'Cargado en memoria · aceleración GPU';

  @override
  String get stateReadyCpuOnly => 'Cargado en memoria · solo CPU';

  @override
  String get settingsModels => 'Modelos locales';

  @override
  String get settingsNoModels =>
      'Aún no hay ningún modelo descargado. Elige uno y descárgalo.';

  @override
  String settingsModelsInstalled(int count, String size) {
    return 'Modelos descargados: $count · $size';
  }

  @override
  String get settingsModelsNote =>
      'Al cambiar de modelo se libera primero la memoria del actual, y el nuevo se carga en la siguiente traducción o conversación. Los archivos se guardan en este dispositivo y funcionan sin conexión una vez descargados.';

  @override
  String get removeModelTitle => '¿Eliminar el archivo del modelo?';

  @override
  String removeModelBody(String name, String size) {
    return 'Se eliminará el archivo del modelo $name ($size). Se volverá a descargar cuando lo necesites.';
  }

  @override
  String removeModelDone(String name) {
    return 'Se eliminó el archivo del modelo $name';
  }

  @override
  String get switchModelBusy =>
      'Se está generando una respuesta. Intenta cambiar de modelo más tarde.';

  @override
  String get modelInUse => 'En uso';

  @override
  String modelApproxSize(String size) {
    return 'Unos $size';
  }

  @override
  String get removeModelTooltip => 'Eliminar el archivo del modelo descargado';

  @override
  String get stateChecking => 'Comprobando los archivos locales…';

  @override
  String get stateMissing => 'Sin descargar';

  @override
  String get stateVerifying => 'Verificando la integridad del archivo…';

  @override
  String stateDownloading(String detail) {
    return 'Descargando · $detail';
  }

  @override
  String get stateLoading => 'Cargando en memoria…';

  @override
  String get stateAvailable => 'Descargado; se carga en el primer uso';

  @override
  String get stateReady => 'Cargado en memoria';

  @override
  String get stateReadyCpu =>
      'Cargado en memoria · La memoria gráfica es insuficiente; se ejecuta en la CPU';

  @override
  String get stateLoadFailed => 'No se pudo cargar el modelo';

  @override
  String get stateDownloadFailed => 'No se pudo descargar el modelo';

  @override
  String stateErrorDetail(String prefix, String error) {
    return '$prefix: $error';
  }

  @override
  String get stateUnknownError => 'Error desconocido';

  @override
  String get bannerChecking => 'Comprobando si hay un modelo local…';

  @override
  String get bannerNoModel => 'Aún no hay un modelo utilizable';

  @override
  String bannerNoModelDetail(String name, String size) {
    return '$name · unos $size. Elígelo y descárgalo en Ajustes.';
  }

  @override
  String get bannerVerifying => 'Verificando el modelo…';

  @override
  String get bannerDownloading => 'Descargando el modelo';

  @override
  String get bannerLoading => 'Cargando el modelo en memoria…';

  @override
  String get bannerLoadFailed => 'No se pudo cargar el modelo';

  @override
  String get bannerDownloadFailed => 'No se pudo descargar el modelo';

  @override
  String downloadRemaining(String time) {
    return 'Quedan $time';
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
  String get translateSourceLabel => 'Original';

  @override
  String get translateInputHint => 'Texto que traduzir…';

  @override
  String get translateAction => 'Traducir';

  @override
  String get translatingLoading => 'Cargando el modelo…';

  @override
  String get resultTranslation => 'Traducción';

  @override
  String get resultDefinition => 'Entrada de diccionario';

  @override
  String get resultEmpty => 'La traducción aparecerá aquí';

  @override
  String get translating => 'Traduciendo…';

  @override
  String get truncatedNotice =>
      'La salida alcanzó el límite de longitud; la traducción puede estar incompleta';

  @override
  String get hintFirstLoad =>
      'El modelo se carga en memoria en el primer uso. Un momento…';

  @override
  String get hintAutoToEnglish => 'Chino detectado: se traducirá al inglés';

  @override
  String get hintAutoToEnglishWord =>
      'Chino detectado: se traducirá al inglés, con entrada de diccionario';

  @override
  String get hintWordEntry =>
      'Se detectó una sola palabra: obtendrás pronunciación, categorías gramaticales y ejemplos bilingües';

  @override
  String get hintChatBusy =>
      'Se está generando una respuesta en el chat. Un momento.';

  @override
  String get hintFirstTranslation =>
      'La primera traducción carga el modelo, así que tardará un poco más';

  @override
  String modelLoaded(String name) {
    return '$name está en memoria';
  }

  @override
  String modelLoadedCpu(String name) {
    return '$name está en memoria (memoria gráfica insuficiente; se ejecuta en la CPU)';
  }

  @override
  String modelDownloaded(String name) {
    return '$name está descargado; se cargará al traducir';
  }

  @override
  String get languageMenuTooltip => 'Elegir el idioma de destino';

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatEmptyTitle => 'Habla con el modelo local';

  @override
  String get chatEmptySubtitle =>
      'La conversación se queda en este dispositivo. No hace falta conexión.';

  @override
  String get chatInputHint => 'Envía un mensaje al modelo local…';

  @override
  String get chatStopTooltip => 'Detener la generación';

  @override
  String get chatCopyTooltip => 'Clic para copiar';

  @override
  String get chatSuggestion1 => 'Preséntate en una frase';

  @override
  String get chatSuggestion2 =>
      'Explica el aprendizaje automático en palabras sencillas';

  @override
  String get chatSuggestion3 => 'Recomienda tres novelas de ciencia ficción';

  @override
  String get chatSuggestion4 => 'Escribe un poema corto sobre el otoño';

  @override
  String get chatNotReady => 'El modelo no está listo';

  @override
  String get chatEmptyReply => 'El modelo no devolvió nada';

  @override
  String get dictionaryExample => 'ej.';

  @override
  String get dictionaryTranslation => 'tr.';

  @override
  String get modelSummaryQwen08b =>
      'El más pequeño y rápido de descargar; suficiente para frases cortas del día a día.';

  @override
  String get modelSummaryMinicpm1b =>
      'Más capaz en este tamaño; más estable en frases largas, contexto y conversación.';

  @override
  String get modelSummaryQwen2b =>
      'Claramente mejor al escribir que el 0.8B; más margen para textos largos y chat de varios turnos.';

  @override
  String get modelSummaryHymt =>
      'Modelo de traducción exclusiva de Tencent Hunyuan, con cientos de idiomas y traducciones más fieles al original; flojo en conversación casual.';

  @override
  String get modelSummaryMinicpm2b =>
      'El más completo de la clase 2B: contexto largo, preguntas complejas y código.';

  @override
  String get modelSummaryGemma =>
      'Fuerte capacidad multilingüe y traducción natural chino-inglés, pero es el más grande y el más lento en cargar.';
}
