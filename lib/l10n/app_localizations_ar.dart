// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get navTranslate => 'الترجمة';

  @override
  String get navChat => 'المحادثة';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get startupFailedTitle => 'تعذّر تشغيل LocTrans';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get actionRedownload => 'إعادة التنزيل';

  @override
  String get actionDownload => 'تنزيل';

  @override
  String get actionSwitch => 'تبديل';

  @override
  String get actionCopy => 'نسخ';

  @override
  String get actionCopied => 'تم النسخ';

  @override
  String get actionPaste => 'لصق';

  @override
  String get actionClear => 'مسح';

  @override
  String get actionStop => 'إيقاف';

  @override
  String get actionSend => 'إرسال';

  @override
  String get actionReleaseMemory => 'تحرير الذاكرة';

  @override
  String get actionOpenSettings => 'فتح الإعدادات';

  @override
  String get actionNewChat => 'محادثة جديدة';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsAppearanceSubtitle =>
      'اختر ألوان الواجهة. تُطبَّق التغييرات فورًا.';

  @override
  String get themeFollowSystem => 'حسب النظام';

  @override
  String get themeFollowSystemSubtitle =>
      'استخدام الوضع الفاتح أو الداكن في النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeLightSubtitle => 'استخدام الواجهة الفاتحة دائمًا';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeDarkSubtitle => 'استخدام الواجهة الداكنة دائمًا';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguageSubtitle =>
      'لغة الواجهة. تُطبَّق التغييرات فورًا.';

  @override
  String get languageSystem => 'لغة النظام';

  @override
  String get languageSystemSubtitle => 'اتّباع اللغة المضبوطة على هذا الجهاز';

  @override
  String get settingsLoadMode => 'تحميل النموذج';

  @override
  String get settingsLoadModeSubtitle =>
      'أين يعمل النموذج في الذاكرة. يُطبَّق التغيير عند التحميل التالي.';

  @override
  String get loadModeAuto => 'تلقائي (موصى به)';

  @override
  String get loadModeAutoSubtitle =>
      'يضع على بطاقة الرسوميات أكبر عدد من الطبقات يتّسع له الذاكرة الحرة ويُبقي الباقي على المعالج.';

  @override
  String get loadModeGpu => 'تسريع GPU';

  @override
  String get loadModeGpuSubtitle =>
      'يفضّل بطاقة الرسوميات: يضع عليها أكبر عدد من الطبقات يتّسع له الذاكرة الحرة، وينتقل إلى المعالج إذا لم تتّسع لأي طبقة.';

  @override
  String get loadModeCpu => 'المعالج فقط';

  @override
  String get loadModeCpuSubtitle =>
      'يشغّل كل الطبقات على المعالج. الأبطأ، لكنه يعمل على أي جهاز.';

  @override
  String get loadDeviceChecking => 'جارٍ فحص عتاد هذا الجهاز…';

  @override
  String get loadDeviceNone => 'لم يُعثر على تسريع رسومي قابل للاستخدام.';

  @override
  String loadDeviceGpu(String name, String free, String total) {
    return '$name · $free حرة من $total';
  }

  @override
  String get loadDeviceGpuGeneric => 'تسريع الرسوميات متاح على هذا الجهاز.';

  @override
  String loadAdviceTitle(String mode) {
    return 'الموصى به: $mode';
  }

  @override
  String get loadAdviceNoGpu =>
      'لا يعمل النموذج هنا بشكل موثوق إلا على المعالج.';

  @override
  String get loadAdviceGpuFits =>
      'الذاكرة الحرة لبطاقة الرسوميات تتّسع للنموذج كاملًا، لذا تسريع GPU هو الأسرع.';

  @override
  String get loadAdvicePartialFit =>
      'بطاقة الرسوميات أصغر من أن تحمل النموذج كاملًا، لذا يضع الوضع التلقائي عليها الطبقات التي تتّسع.';

  @override
  String get loadAdviceSharedMemory =>
      'يتشارك المعالج وبطاقة الرسوميات الذاكرة هنا، لذا لا يستهلك تسريع GPU ذاكرة إضافية.';

  @override
  String get loadAdviceGpuWeb =>
      'يدعم هذا المتصفح WebGPU، فيمكن تشغيل النموذج على بطاقة الرسوميات.';

  @override
  String get loadAdviceUnknownGpu =>
      'لم تُبلّغ بطاقة الرسوميات عن ذاكرتها؛ سيُكيّف الوضع التلقائي التحميل عند التشغيل.';

  @override
  String get actionUseRecommended => 'استخدام هذا';

  @override
  String get switchLoadModeBusy => 'جارٍ إنشاء رد. أعد المحاولة بعد انتهائه.';

  @override
  String get stateReadyGpu => 'تم التحميل في الذاكرة · تسريع GPU';

  @override
  String get stateReadyCpuOnly => 'تم التحميل في الذاكرة · المعالج فقط';

  @override
  String get settingsModels => 'النماذج المحلية';

  @override
  String get settingsNoModels =>
      'لم يتم تنزيل أي نموذج بعد. اختر نموذجًا ونزّله.';

  @override
  String settingsModelsInstalled(int count, String size) {
    return 'النماذج المنزّلة: $count · $size';
  }

  @override
  String get settingsModelsNote =>
      'عند تبديل النموذج تُحرَّر ذاكرة النموذج الحالي أولًا، ويُحمَّل النموذج الجديد عند الترجمة أو المحادثة التالية. تبقى الملفات على هذا الجهاز وتعمل دون اتصال بعد تنزيلها.';

  @override
  String get removeModelTitle => 'حذف ملف النموذج؟';

  @override
  String removeModelBody(String name, String size) {
    return 'سيُحذف ملف النموذج $name ($size). سيُعاد تنزيله عند الحاجة.';
  }

  @override
  String removeModelDone(String name) {
    return 'تم حذف ملف النموذج $name';
  }

  @override
  String get switchModelBusy => 'يجري إنشاء رد. حاول تبديل النموذج لاحقًا.';

  @override
  String get modelInUse => 'قيد الاستخدام';

  @override
  String modelApproxSize(String size) {
    return 'نحو $size';
  }

  @override
  String get removeModelTooltip => 'حذف ملف النموذج المنزّل';

  @override
  String get stateChecking => 'جارٍ فحص الملفات المحلية…';

  @override
  String get stateMissing => 'غير منزّل';

  @override
  String get stateVerifying => 'جارٍ التحقق من سلامة الملف…';

  @override
  String stateDownloading(String detail) {
    return 'جارٍ التنزيل · $detail';
  }

  @override
  String get stateLoading => 'جارٍ التحميل إلى الذاكرة…';

  @override
  String get stateAvailable => 'منزّل؛ يُحمَّل عند أول استخدام';

  @override
  String get stateReady => 'محمّل في الذاكرة';

  @override
  String get stateReadyCpu =>
      'محمّل في الذاكرة · ذاكرة الرسومات غير كافية، يعمل على المعالج';

  @override
  String get stateLoadFailed => 'تعذّر تحميل النموذج';

  @override
  String get stateDownloadFailed => 'تعذّر تنزيل النموذج';

  @override
  String stateErrorDetail(String prefix, String error) {
    return '$prefix: $error';
  }

  @override
  String get stateUnknownError => 'خطأ غير معروف';

  @override
  String get bannerChecking => 'جارٍ البحث عن نموذج محلي…';

  @override
  String get bannerNoModel => 'لا يوجد نموذج قابل للاستخدام بعد';

  @override
  String bannerNoModelDetail(String name, String size) {
    return '$name · نحو $size. اختره ونزّله من الإعدادات.';
  }

  @override
  String get bannerVerifying => 'جارٍ التحقق من النموذج…';

  @override
  String get bannerDownloading => 'جارٍ تنزيل النموذج';

  @override
  String get bannerLoading => 'جارٍ تحميل النموذج إلى الذاكرة…';

  @override
  String get bannerLoadFailed => 'تعذّر تحميل النموذج';

  @override
  String get bannerDownloadFailed => 'تعذّر تنزيل النموذج';

  @override
  String downloadRemaining(String time) {
    return 'تبقّى $time';
  }

  @override
  String durationSeconds(int seconds) {
    return '$seconds ث';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes د';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes د $seconds ث';
  }

  @override
  String get translateSourceLabel => 'النص الأصلي';

  @override
  String get translateInputHint => 'النص المراد ترجمته…';

  @override
  String get translateAction => 'ترجمة';

  @override
  String get translatingLoading => 'جارٍ تحميل النموذج…';

  @override
  String get resultTranslation => 'الترجمة';

  @override
  String get resultDefinition => 'مدخل معجمي';

  @override
  String get resultEmpty => 'ستظهر الترجمة هنا';

  @override
  String get translating => 'جارٍ الترجمة…';

  @override
  String get truncatedNotice =>
      'بلغ الإخراج حد الطول؛ قد تكون الترجمة غير مكتملة';

  @override
  String get hintFirstLoad =>
      'يُحمَّل النموذج إلى الذاكرة عند أول استخدام. لحظة…';

  @override
  String get hintAutoToEnglish => 'تم اكتشاف الصينية: ستُترجم إلى الإنجليزية';

  @override
  String get hintAutoToEnglishWord =>
      'تم اكتشاف الصينية: ستُترجم إلى الإنجليزية مع مدخل معجمي';

  @override
  String get hintWordEntry =>
      'تم اكتشاف كلمة واحدة: ستحصل على النطق وأقسام الكلام وأمثلة ثنائية اللغة';

  @override
  String get hintChatBusy => 'يجري إنشاء رد في صفحة المحادثة. لحظة.';

  @override
  String get hintFirstTranslation =>
      'الترجمة الأولى تحمّل النموذج، لذا تستغرق وقتًا أطول قليلًا';

  @override
  String modelLoaded(String name) {
    return '$name في الذاكرة';
  }

  @override
  String modelLoadedCpu(String name) {
    return '$name في الذاكرة (ذاكرة الرسومات غير كافية، يعمل على المعالج)';
  }

  @override
  String modelDownloaded(String name) {
    return '$name منزّل؛ يُحمَّل عند الترجمة';
  }

  @override
  String get languageMenuTooltip => 'اختيار لغة الهدف';

  @override
  String get chatTitle => 'المحادثة';

  @override
  String get chatEmptyTitle => 'تحدّث مع النموذج المحلي';

  @override
  String get chatEmptySubtitle =>
      'تبقى المحادثة على هذا الجهاز. لا حاجة للشبكة.';

  @override
  String get chatInputHint => 'أرسل رسالة إلى النموذج المحلي…';

  @override
  String get chatStopTooltip => 'إيقاف الإنشاء';

  @override
  String get chatCopyTooltip => 'انقر للنسخ';

  @override
  String get chatSuggestion1 => 'عرّف بنفسك في جملة واحدة';

  @override
  String get chatSuggestion2 => 'اشرح تعلّم الآلة بكلمات بسيطة';

  @override
  String get chatSuggestion3 => 'اقترح ثلاث روايات خيال علمي';

  @override
  String get chatSuggestion4 => 'اكتب قصيدة قصيرة عن الخريف';

  @override
  String get chatNotReady => 'النموذج غير جاهز';

  @override
  String get chatEmptyReply => 'لم يُرجع النموذج أي شيء';

  @override
  String get dictionaryExample => 'مثال';

  @override
  String get dictionaryTranslation => 'ترجمة';

  @override
  String get modelSummaryQwen08b =>
      'الأصغر والأسرع تنزيلًا؛ يكفي للجمل القصيرة اليومية.';

  @override
  String get modelSummaryMinicpm1b =>
      'أقدر في هذا الحجم؛ وأثبت في الجمل الطويلة والسياق والمحادثة.';

  @override
  String get modelSummaryQwen2b =>
      'أفضل بوضوح في الكتابة من 0.8B؛ ومساحة أكبر للنصوص الطويلة والمحادثات متعددة الأدوار.';

  @override
  String get modelSummaryHymt =>
      'نموذج Tencent Hunyuan المخصص للترجمة، يدعم مئات اللغات بترجمات أقرب إلى الأصل؛ لكنه أضعف في الدردشة.';

  @override
  String get modelSummaryMinicpm2b =>
      'الأقوى شاملًا في فئة 2B: سياق طويل وأسئلة معقدة وبرمجة.';

  @override
  String get modelSummaryGemma =>
      'قدرة قوية على تعدد اللغات وترجمة طبيعية بين الصينية والإنجليزية، لكنه الأكبر والأبطأ في التحميل.';
}
