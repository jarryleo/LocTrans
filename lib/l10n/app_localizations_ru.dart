// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get navTranslate => 'Перевод';

  @override
  String get navChat => 'Чат';

  @override
  String get navSettings => 'Настройки';

  @override
  String get startupFailedTitle => 'Не удалось запустить LocTrans';

  @override
  String get actionCancel => 'Отмена';

  @override
  String get actionDelete => 'Удалить';

  @override
  String get actionRetry => 'Повторить';

  @override
  String get actionRedownload => 'Скачать заново';

  @override
  String get actionDownload => 'Скачать';

  @override
  String get actionSwitch => 'Переключить';

  @override
  String get actionCopy => 'Копировать';

  @override
  String get actionCopied => 'Скопировано';

  @override
  String get actionPaste => 'Вставить';

  @override
  String get actionClear => 'Очистить';

  @override
  String get actionStop => 'Остановить';

  @override
  String get actionSend => 'Отправить';

  @override
  String get actionReleaseMemory => 'Освободить память';

  @override
  String get actionOpenSettings => 'Открыть настройки';

  @override
  String get actionNewChat => 'Новый чат';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsAppearance => 'Внешний вид';

  @override
  String get settingsAppearanceSubtitle =>
      'Выберите цвета интерфейса. Изменения применяются сразу.';

  @override
  String get themeFollowSystem => 'Как в системе';

  @override
  String get themeFollowSystemSubtitle =>
      'Использовать светлую или тёмную тему системы';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeLightSubtitle => 'Всегда использовать светлый интерфейс';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeDarkSubtitle => 'Всегда использовать тёмный интерфейс';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsLanguageSubtitle =>
      'Язык интерфейса. Изменения применяются сразу.';

  @override
  String get languageSystem => 'Системный язык';

  @override
  String get languageSystemSubtitle =>
      'Следовать языку, заданному на устройстве';

  @override
  String get settingsLoadMode => 'Загрузка модели';

  @override
  String get settingsLoadModeSubtitle =>
      'Где модель работает в памяти. Изменение применяется при следующей загрузке.';

  @override
  String get loadModeAuto => 'Автоматически (рекомендуется)';

  @override
  String get loadModeAutoSubtitle =>
      'Размещает на видеокарте столько слоёв, сколько помещается в свободную память, остальное оставляет на CPU.';

  @override
  String get loadModeGpu => 'Ускорение на GPU';

  @override
  String get loadModeGpuSubtitle =>
      'Предпочитает видеокарту: размещает на ней столько слоёв, сколько помещается, и переходит на CPU, если не помещается ни один.';

  @override
  String get loadModeCpu => 'Только CPU';

  @override
  String get loadModeCpuSubtitle =>
      'Выполняет все слои на процессоре. Самый медленный вариант, но подходит любому устройству.';

  @override
  String get loadDeviceChecking => 'Проверка оборудования этого устройства…';

  @override
  String get loadDeviceNone => 'Подходящее ускорение на видеокарте не найдено.';

  @override
  String loadDeviceGpu(String name, String free, String total) {
    return '$name · свободно $free из $total';
  }

  @override
  String get loadDeviceGpuGeneric =>
      'На этом устройстве доступно ускорение на видеокарте.';

  @override
  String loadAdviceTitle(String mode) {
    return 'Рекомендация: $mode';
  }

  @override
  String get loadAdviceNoGpu => 'Здесь модель надёжно работает только на CPU.';

  @override
  String get loadAdviceGpuFits =>
      'Свободной памяти видеокарты хватает на всю модель, ускорение на GPU будет самым быстрым.';

  @override
  String get loadAdvicePartialFit =>
      'Видеокарта слишком мала для всей модели; автоматический режим оставит на ней те слои, что помещаются.';

  @override
  String get loadAdviceSharedMemory =>
      'Процессор и видеокарта используют общую память, поэтому ускорение на GPU не требует дополнительной памяти.';

  @override
  String get loadAdviceGpuWeb =>
      'Этот браузер поддерживает WebGPU, модель может работать на видеокарте.';

  @override
  String get loadAdviceUnknownGpu =>
      'Видеокарта не сообщила объём памяти; автоматический режим подстроится при загрузке.';

  @override
  String get actionUseRecommended => 'Использовать этот';

  @override
  String get switchLoadModeBusy =>
      'Идёт создание ответа. Повторите попытку после завершения.';

  @override
  String get stateReadyGpu => 'Загружено в память · ускорение на GPU';

  @override
  String get stateReadyCpuOnly => 'Загружено в память · только CPU';

  @override
  String get settingsModels => 'Локальные модели';

  @override
  String get settingsNoModels =>
      'Ни одна модель ещё не скачана. Выберите модель и скачайте её.';

  @override
  String settingsModelsInstalled(int count, String size) {
    return 'Скачано моделей: $count · $size';
  }

  @override
  String get settingsModelsNote =>
      'При смене модели сначала освобождается память текущей, а новая загрузится при следующем переводе или чате. Файлы хранятся на устройстве и работают без сети после загрузки.';

  @override
  String get removeModelTitle => 'Удалить файл модели?';

  @override
  String removeModelBody(String name, String size) {
    return 'Файл модели $name ($size) будет удалён. При необходимости он скачается снова.';
  }

  @override
  String removeModelDone(String name) {
    return 'Файл модели $name удалён';
  }

  @override
  String get switchModelBusy =>
      'Идёт генерация ответа. Попробуйте сменить модель позже.';

  @override
  String get modelInUse => 'Используется';

  @override
  String modelApproxSize(String size) {
    return 'Около $size';
  }

  @override
  String get removeModelTooltip => 'Удалить скачанный файл модели';

  @override
  String get stateChecking => 'Проверка локальных файлов…';

  @override
  String get stateMissing => 'Не скачано';

  @override
  String get stateVerifying => 'Проверка целостности файла…';

  @override
  String stateDownloading(String detail) {
    return 'Загрузка · $detail';
  }

  @override
  String get stateLoading => 'Загрузка в память…';

  @override
  String get stateAvailable => 'Скачано; загрузится при первом использовании';

  @override
  String get stateReady => 'Загружено в память';

  @override
  String get stateReadyCpu =>
      'Загружено в память · Не хватает видеопамяти, работа на CPU';

  @override
  String get stateLoadFailed => 'Не удалось загрузить модель';

  @override
  String get stateDownloadFailed => 'Не удалось скачать модель';

  @override
  String stateErrorDetail(String prefix, String error) {
    return '$prefix: $error';
  }

  @override
  String get stateUnknownError => 'Неизвестная ошибка';

  @override
  String get bannerChecking => 'Поиск локальной модели…';

  @override
  String get bannerNoModel => 'Пока нет доступной модели';

  @override
  String bannerNoModelDetail(String name, String size) {
    return '$name · около $size. Выберите и скачайте в настройках.';
  }

  @override
  String get bannerVerifying => 'Проверка модели…';

  @override
  String get bannerDownloading => 'Загрузка модели';

  @override
  String get bannerLoading => 'Загрузка модели в память…';

  @override
  String get bannerLoadFailed => 'Не удалось загрузить модель';

  @override
  String get bannerDownloadFailed => 'Не удалось скачать модель';

  @override
  String downloadRemaining(String time) {
    return 'Осталось $time';
  }

  @override
  String durationSeconds(int seconds) {
    return '$seconds с';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes мин $seconds с';
  }

  @override
  String get translateSourceLabel => 'Исходный текст';

  @override
  String get translateInputHint => 'Текст для перевода…';

  @override
  String get translateAction => 'Перевести';

  @override
  String get translatingLoading => 'Загрузка модели…';

  @override
  String get resultTranslation => 'Перевод';

  @override
  String get resultDefinition => 'Словарная статья';

  @override
  String get resultEmpty => 'Перевод появится здесь';

  @override
  String get translating => 'Перевод…';

  @override
  String get truncatedNotice =>
      'Вывод достиг лимита длины; перевод может быть неполным';

  @override
  String get hintFirstLoad =>
      'При первом использовании модель загружается в память. Подождите…';

  @override
  String get hintAutoToEnglish => 'Обнаружен китайский: перевод на английский';

  @override
  String get hintAutoToEnglishWord =>
      'Обнаружен китайский: перевод на английский со словарной статьёй';

  @override
  String get hintWordEntry =>
      'Распознано одно слово: произношение, части речи и двуязычные примеры';

  @override
  String get hintChatBusy => 'В чате генерируется ответ. Подождите.';

  @override
  String get hintFirstTranslation =>
      'Первый перевод загружает модель, поэтому занимает чуть больше времени';

  @override
  String modelLoaded(String name) {
    return '$name в памяти';
  }

  @override
  String modelLoadedCpu(String name) {
    return '$name в памяти (не хватает видеопамяти, работа на CPU)';
  }

  @override
  String modelDownloaded(String name) {
    return '$name скачана; загрузится при переводе';
  }

  @override
  String get languageMenuTooltip => 'Выбрать язык перевода';

  @override
  String get chatTitle => 'Чат';

  @override
  String get chatEmptyTitle => 'Поговорите с локальной моделью';

  @override
  String get chatEmptySubtitle =>
      'Переписка остаётся на этом устройстве. Сеть не нужна.';

  @override
  String get chatInputHint => 'Сообщение локальной модели…';

  @override
  String get chatStopTooltip => 'Остановить генерацию';

  @override
  String get chatCopyTooltip => 'Нажмите, чтобы копировать';

  @override
  String get chatSuggestion1 => 'Представься в одном предложении';

  @override
  String get chatSuggestion2 => 'Объясни машинное обучение простыми словами';

  @override
  String get chatSuggestion3 => 'Посоветуй три научно-фантастических романа';

  @override
  String get chatSuggestion4 => 'Напиши короткое стихотворение об осени';

  @override
  String get chatNotReady => 'Модель не готова';

  @override
  String get chatEmptyReply => 'Модель ничего не вернула';

  @override
  String get dictionaryExample => 'прим.';

  @override
  String get dictionaryTranslation => 'пер.';

  @override
  String get modelSummaryQwen08b =>
      'Самая маленькая и быстро скачивается; достаточно для коротких повседневных фраз.';

  @override
  String get modelSummaryMinicpm1b =>
      'Сильнее в этом размере; устойчивее на длинных фразах, контексте и в беседе.';

  @override
  String get modelSummaryQwen2b =>
      'Заметно лучше пишет, чем 0.8B; больше запаса для длинных текстов и многошагового чата.';

  @override
  String get modelSummaryHymt =>
      'Модель Tencent Hunyuan только для перевода: сотни языков и перевод ближе к оригиналу; слабее в светской беседе.';

  @override
  String get modelSummaryMinicpm2b =>
      'Самый сильный универсал в классе 2B: длинный контекст, сложные вопросы и код.';

  @override
  String get modelSummaryGemma =>
      'Сильная многоязычность и естественный перевод между китайским и английским, но самая большая и медленно загружается.';
}
