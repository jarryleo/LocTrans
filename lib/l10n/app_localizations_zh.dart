// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get navTranslate => '翻译';

  @override
  String get navChat => '对话';

  @override
  String get navSettings => '设置';

  @override
  String get startupFailedTitle => 'LocTrans 启动失败';

  @override
  String get actionCancel => '取消';

  @override
  String get actionDelete => '删除';

  @override
  String get actionRetry => '重试';

  @override
  String get actionRedownload => '重新下载';

  @override
  String get actionDownload => '下载';

  @override
  String get actionSwitch => '切换';

  @override
  String get actionCopy => '复制';

  @override
  String get actionCopied => '已复制';

  @override
  String get actionPaste => '粘贴';

  @override
  String get actionClear => '清空';

  @override
  String get actionStop => '停止';

  @override
  String get actionSend => '发送';

  @override
  String get actionReleaseMemory => '释放内存';

  @override
  String get actionOpenSettings => '去设置';

  @override
  String get actionNewChat => '新对话';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsAppearance => '外观';

  @override
  String get settingsAppearanceSubtitle => '选择界面配色，切换后立即生效';

  @override
  String get themeFollowSystem => '跟随系统';

  @override
  String get themeFollowSystemSubtitle => '跟随系统的浅色或深色设置';

  @override
  String get themeLight => '浅色';

  @override
  String get themeLightSubtitle => '始终使用浅色界面';

  @override
  String get themeDark => '深色';

  @override
  String get themeDarkSubtitle => '始终使用深色界面';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLanguageSubtitle => '选择界面语言，切换后立即生效';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get languageSystemSubtitle => '使用系统设备的语言';

  @override
  String get settingsLoadMode => '模型加载';

  @override
  String get settingsLoadModeSubtitle => '选择模型在哪种硬件上运行，改动会在下次加载模型时生效。';

  @override
  String get loadModeAuto => '自动（推荐）';

  @override
  String get loadModeAutoSubtitle => '按显卡空闲显存尽量多放层，放不下的部分留在 CPU 上。';

  @override
  String get loadModeGpu => 'GPU 加速';

  @override
  String get loadModeGpuSubtitle => '优先使用显卡：按空闲显存放尽量多的层，完全放不下时改用 CPU。';

  @override
  String get loadModeCpu => '仅 CPU';

  @override
  String get loadModeCpuSubtitle => '所有层都在处理器上运行。速度最慢，但任何设备都能用。';

  @override
  String get loadDeviceChecking => '正在检测本机硬件…';

  @override
  String get loadDeviceNone => '未检测到可用的显卡加速。';

  @override
  String loadDeviceGpu(String name, String free, String total) {
    return '$name · 空闲 $free / 共 $total';
  }

  @override
  String get loadDeviceGpuGeneric => '本机支持显卡加速。';

  @override
  String loadAdviceTitle(String mode) {
    return '建议：$mode';
  }

  @override
  String get loadAdviceNoGpu => '本机只能用 CPU 稳定运行。';

  @override
  String get loadAdviceGpuFits => '显卡空闲显存足以放下整个模型，GPU 加速最快。';

  @override
  String get loadAdvicePartialFit => '显卡显存放不下整个模型，自动模式会尽量多放几层在显卡上。';

  @override
  String get loadAdviceSharedMemory => '本机的 CPU 和显卡共享内存，交给显卡运行不额外占用内存。';

  @override
  String get loadAdviceGpuWeb => '浏览器支持 WebGPU，可以交给显卡运行。';

  @override
  String get loadAdviceUnknownGpu => '显卡没有报告显存大小，自动模式会在加载时按空闲显存适配。';

  @override
  String get actionUseRecommended => '采用建议';

  @override
  String get switchLoadModeBusy => '正在生成回复，请稍后再切换加载方式。';

  @override
  String get stateReadyGpu => '已加载到内存 · GPU 加速';

  @override
  String get stateReadyCpuOnly => '已加载到内存 · 仅 CPU';

  @override
  String get settingsModels => '本地模型';

  @override
  String get settingsNoModels => '还没有下载任何模型，先选一个再下载';

  @override
  String settingsModelsInstalled(int count, String size) {
    return '已下载 $count 个，占用约 $size';
  }

  @override
  String get settingsModelsNote =>
      '切换模型会先释放当前模型占用的内存，之后在下次翻译或对话时加载。模型文件保存在本机，下载完成后即可离线使用。';

  @override
  String get removeModelTitle => '删除模型文件？';

  @override
  String removeModelBody(String name, String size) {
    return '将删除 $name 的模型文件（$size），之后需要时再下载。';
  }

  @override
  String removeModelDone(String name) {
    return '已删除 $name 的模型文件';
  }

  @override
  String get switchModelBusy => '正在生成回复，请稍后再切换模型';

  @override
  String get modelInUse => '使用中';

  @override
  String modelApproxSize(String size) {
    return '约 $size';
  }

  @override
  String get removeModelTooltip => '删除已下载的模型文件';

  @override
  String get stateChecking => '正在检查本地文件…';

  @override
  String get stateMissing => '尚未下载';

  @override
  String get stateVerifying => '正在校验文件完整性…';

  @override
  String stateDownloading(String detail) {
    return '正在下载 · $detail';
  }

  @override
  String get stateLoading => '正在加载到内存…';

  @override
  String get stateAvailable => '已下载，首次使用时加载到内存';

  @override
  String get stateReady => '已加载到内存';

  @override
  String get stateReadyCpu => '已加载到内存 · 显卡显存不足，改用 CPU 运行';

  @override
  String get stateLoadFailed => '模型加载失败';

  @override
  String get stateDownloadFailed => '模型下载失败';

  @override
  String stateErrorDetail(String prefix, String error) {
    return '$prefix：$error';
  }

  @override
  String get stateUnknownError => '未知错误';

  @override
  String get bannerChecking => '正在检查本地模型…';

  @override
  String get bannerNoModel => '还没有可用的模型';

  @override
  String bannerNoModelDetail(String name, String size) {
    return '$name · 约 $size，到设置页选择并下载';
  }

  @override
  String get bannerVerifying => '正在校验模型…';

  @override
  String get bannerDownloading => '正在下载模型';

  @override
  String get bannerLoading => '正在加载模型到内存…';

  @override
  String get bannerLoadFailed => '模型加载失败';

  @override
  String get bannerDownloadFailed => '模型下载失败';

  @override
  String downloadRemaining(String time) {
    return '剩余 $time';
  }

  @override
  String durationSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes分$seconds秒';
  }

  @override
  String get translateSourceLabel => '原文';

  @override
  String get translateInputHint => '输入要翻译的文本…';

  @override
  String get translateAction => '翻译';

  @override
  String get translatingLoading => '加载模型中…';

  @override
  String get resultTranslation => '译文';

  @override
  String get resultDefinition => '释义';

  @override
  String get resultEmpty => '译文会显示在这里';

  @override
  String get translating => '正在翻译…';

  @override
  String get truncatedNotice => '输出达到长度上限，译文可能不完整';

  @override
  String get hintFirstLoad => '首次使用需要把模型加载到内存，请稍候…';

  @override
  String get hintAutoToEnglish => '检测到中文，将翻译成英语';

  @override
  String get hintAutoToEnglishWord => '检测到中文，将翻译成英语，并按词典给出释义';

  @override
  String get hintWordEntry => '识别为单个词，将按词典给出读音、词性与双语例句';

  @override
  String get hintChatBusy => '对话页正在生成回复，请稍候';

  @override
  String get hintFirstTranslation => '首次翻译需要先加载模型，会多等一会儿';

  @override
  String modelLoaded(String name) {
    return '$name 已加载到内存';
  }

  @override
  String modelLoadedCpu(String name) {
    return '$name 已加载到内存（显卡显存不足，改用 CPU）';
  }

  @override
  String modelDownloaded(String name) {
    return '$name 已下载，点击翻译时才会加载到内存';
  }

  @override
  String get languageMenuTooltip => '选择目标语言';

  @override
  String get chatTitle => '对话';

  @override
  String get chatEmptyTitle => '和本地模型聊两句';

  @override
  String get chatEmptySubtitle => '对话只在设备上进行，不需要联网';

  @override
  String get chatInputHint => '给本地模型发个消息…';

  @override
  String get chatStopTooltip => '停止生成';

  @override
  String get chatCopyTooltip => '点击复制';

  @override
  String get chatSuggestion1 => '用一句话介绍一下你自己';

  @override
  String get chatSuggestion2 => '用通俗的话解释什么是机器学习';

  @override
  String get chatSuggestion3 => '推荐三本科幻小说';

  @override
  String get chatSuggestion4 => '写一首关于秋天的小诗';

  @override
  String get chatNotReady => '模型未就绪';

  @override
  String get chatEmptyReply => '模型没有返回内容';

  @override
  String get dictionaryExample => '例';

  @override
  String get dictionaryTranslation => '译';

  @override
  String get modelSummaryQwen08b => '体积最小、下载最快，日常短句翻译够用。';

  @override
  String get modelSummaryMinicpm1b => '同尺寸里能力更强，长句、上下文和对话更稳。';

  @override
  String get modelSummaryQwen2b => '比 0.8B 明显更能写，长句、长文和多轮对话更从容。';

  @override
  String get modelSummaryHymt => '腾讯混元的翻译专用模型，支持上百种语言，译文更贴近原文；闲聊不如通用模型。';

  @override
  String get modelSummaryMinicpm2b => '2B 档里综合能力最强，长上下文、复杂问答和代码都更稳。';

  @override
  String get modelSummaryGemma => '多语言能力强，中英互译自然，但体积最大、加载也最慢。';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get navTranslate => '翻譯';

  @override
  String get navChat => '對話';

  @override
  String get navSettings => '設定';

  @override
  String get startupFailedTitle => 'LocTrans 無法啟動';

  @override
  String get actionCancel => '取消';

  @override
  String get actionDelete => '刪除';

  @override
  String get actionRetry => '重試';

  @override
  String get actionRedownload => '重新下載';

  @override
  String get actionDownload => '下載';

  @override
  String get actionSwitch => '切換';

  @override
  String get actionCopy => '複製';

  @override
  String get actionCopied => '已複製';

  @override
  String get actionPaste => '貼上';

  @override
  String get actionClear => '清除';

  @override
  String get actionStop => '停止';

  @override
  String get actionSend => '傳送';

  @override
  String get actionReleaseMemory => '釋放記憶體';

  @override
  String get actionOpenSettings => '前往設定';

  @override
  String get actionNewChat => '新對話';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsAppearance => '外觀';

  @override
  String get settingsAppearanceSubtitle => '選擇介面配色，切換後立即生效';

  @override
  String get themeFollowSystem => '跟隨系統';

  @override
  String get themeFollowSystemSubtitle => '跟隨系統的淺色或深色設定';

  @override
  String get themeLight => '淺色';

  @override
  String get themeLightSubtitle => '始終使用淺色介面';

  @override
  String get themeDark => '深色';

  @override
  String get themeDarkSubtitle => '始終使用深色介面';

  @override
  String get settingsLanguage => '語言';

  @override
  String get settingsLanguageSubtitle => '選擇介面語言，切換後立即生效';

  @override
  String get languageSystem => '跟隨系統';

  @override
  String get languageSystemSubtitle => '使用系統裝置的語言';

  @override
  String get settingsLoadMode => '模型載入';

  @override
  String get settingsLoadModeSubtitle => '選擇模型在哪種硬體上執行，變更會在下次載入模型時生效。';

  @override
  String get loadModeAuto => '自動（推薦）';

  @override
  String get loadModeAutoSubtitle => '依顯示卡閒置記憶體盡量多放層，放不下的部分留在 CPU 上。';

  @override
  String get loadModeGpu => 'GPU 加速';

  @override
  String get loadModeGpuSubtitle => '優先使用顯示卡：依閒置記憶體放盡量多的層，完全放不下時改用 CPU。';

  @override
  String get loadModeCpu => '僅 CPU';

  @override
  String get loadModeCpuSubtitle => '所有層都在處理器上執行。速度最慢，但任何裝置都能用。';

  @override
  String get loadDeviceChecking => '正在偵測本機硬體…';

  @override
  String get loadDeviceNone => '未偵測到可用的顯示卡加速。';

  @override
  String loadDeviceGpu(String name, String free, String total) {
    return '$name · 閒置 $free / 共 $total';
  }

  @override
  String get loadDeviceGpuGeneric => '本機支援顯示卡加速。';

  @override
  String loadAdviceTitle(String mode) {
    return '建議：$mode';
  }

  @override
  String get loadAdviceNoGpu => '本機只能用 CPU 穩定執行。';

  @override
  String get loadAdviceGpuFits => '顯示卡閒置記憶體足以放下整個模型，GPU 加速最快。';

  @override
  String get loadAdvicePartialFit => '顯示卡記憶體放不下整個模型，自動模式會盡量多放幾層在顯示卡上。';

  @override
  String get loadAdviceSharedMemory => '本機的 CPU 和顯示卡共用記憶體，交給顯示卡執行不額外佔用記憶體。';

  @override
  String get loadAdviceGpuWeb => '瀏覽器支援 WebGPU，可以交給顯示卡執行。';

  @override
  String get loadAdviceUnknownGpu => '顯示卡沒有回報記憶體大小，自動模式會在載入時依閒置記憶體調整。';

  @override
  String get actionUseRecommended => '採用建議';

  @override
  String get switchLoadModeBusy => '正在生成回覆，請稍後再切換載入方式。';

  @override
  String get stateReadyGpu => '已載入到記憶體 · GPU 加速';

  @override
  String get stateReadyCpuOnly => '已載入到記憶體 · 僅 CPU';

  @override
  String get settingsModels => '本機模型';

  @override
  String get settingsNoModels => '還沒有下載任何模型，先選一個再下載';

  @override
  String settingsModelsInstalled(int count, String size) {
    return '已下載 $count 個，佔用約 $size';
  }

  @override
  String get settingsModelsNote =>
      '切換模型會先釋放目前模型佔用的記憶體，之後在下次翻譯或對話時載入。模型檔案保存在本機，下載完成後即可離線使用。';

  @override
  String get removeModelTitle => '刪除模型檔案？';

  @override
  String removeModelBody(String name, String size) {
    return '將刪除 $name 的模型檔案（$size），之後需要時再下載。';
  }

  @override
  String removeModelDone(String name) {
    return '已刪除 $name 的模型檔案';
  }

  @override
  String get switchModelBusy => '正在生成回覆，請稍後再切換模型';

  @override
  String get modelInUse => '使用中';

  @override
  String modelApproxSize(String size) {
    return '約 $size';
  }

  @override
  String get removeModelTooltip => '刪除已下載的模型檔案';

  @override
  String get stateChecking => '正在檢查本機檔案…';

  @override
  String get stateMissing => '尚未下載';

  @override
  String get stateVerifying => '正在驗證檔案完整性…';

  @override
  String stateDownloading(String detail) {
    return '正在下載 · $detail';
  }

  @override
  String get stateLoading => '正在載入到記憶體…';

  @override
  String get stateAvailable => '已下載，首次使用時載入到記憶體';

  @override
  String get stateReady => '已載入到記憶體';

  @override
  String get stateReadyCpu => '已載入到記憶體 · 顯示卡記憶體不足，改用 CPU 執行';

  @override
  String get stateLoadFailed => '模型載入失敗';

  @override
  String get stateDownloadFailed => '模型下載失敗';

  @override
  String stateErrorDetail(String prefix, String error) {
    return '$prefix：$error';
  }

  @override
  String get stateUnknownError => '未知錯誤';

  @override
  String get bannerChecking => '正在檢查本機模型…';

  @override
  String get bannerNoModel => '還沒有可用的模型';

  @override
  String bannerNoModelDetail(String name, String size) {
    return '$name · 約 $size，到設定頁選擇並下載';
  }

  @override
  String get bannerVerifying => '正在驗證模型…';

  @override
  String get bannerDownloading => '正在下載模型';

  @override
  String get bannerLoading => '正在載入模型到記憶體…';

  @override
  String get bannerLoadFailed => '模型載入失敗';

  @override
  String get bannerDownloadFailed => '模型下載失敗';

  @override
  String downloadRemaining(String time) {
    return '剩餘 $time';
  }

  @override
  String durationSeconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes 分';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes 分 $seconds 秒';
  }

  @override
  String get translateSourceLabel => '原文';

  @override
  String get translateInputHint => '輸入要翻譯的文字…';

  @override
  String get translateAction => '翻譯';

  @override
  String get translatingLoading => '載入模型中…';

  @override
  String get resultTranslation => '譯文';

  @override
  String get resultDefinition => '釋義';

  @override
  String get resultEmpty => '譯文會顯示在這裡';

  @override
  String get translating => '正在翻譯…';

  @override
  String get truncatedNotice => '輸出達到長度上限，譯文可能不完整';

  @override
  String get hintFirstLoad => '首次使用需要把模型載入到記憶體，請稍候…';

  @override
  String get hintAutoToEnglish => '偵測到中文，將翻譯成英文';

  @override
  String get hintAutoToEnglishWord => '偵測到中文，將翻譯成英文，並按詞典給出釋義';

  @override
  String get hintWordEntry => '辨識為單一字詞，將按詞典給出讀音、詞性與雙語例句';

  @override
  String get hintChatBusy => '對話頁正在生成回覆，請稍候';

  @override
  String get hintFirstTranslation => '首次翻譯需要先載入模型，會多等一會兒';

  @override
  String modelLoaded(String name) {
    return '$name 已載入到記憶體';
  }

  @override
  String modelLoadedCpu(String name) {
    return '$name 已載入到記憶體（顯示卡記憶體不足，改用 CPU）';
  }

  @override
  String modelDownloaded(String name) {
    return '$name 已下載，點擊翻譯時才會載入到記憶體';
  }

  @override
  String get languageMenuTooltip => '選擇目標語言';

  @override
  String get chatTitle => '對話';

  @override
  String get chatEmptyTitle => '和本機模型聊兩句';

  @override
  String get chatEmptySubtitle => '對話只在裝置上進行，不需要連網';

  @override
  String get chatInputHint => '給本機模型傳個訊息…';

  @override
  String get chatStopTooltip => '停止生成';

  @override
  String get chatCopyTooltip => '點擊複製';

  @override
  String get chatSuggestion1 => '用一句話介紹你自己';

  @override
  String get chatSuggestion2 => '用淺白的話解釋什麼是機器學習';

  @override
  String get chatSuggestion3 => '推薦三本科幻小說';

  @override
  String get chatSuggestion4 => '寫一首關於秋天的小詩';

  @override
  String get chatNotReady => '模型未就緒';

  @override
  String get chatEmptyReply => '模型沒有傳回內容';

  @override
  String get dictionaryExample => '例';

  @override
  String get dictionaryTranslation => '譯';

  @override
  String get modelSummaryQwen08b => '體積最小、下載最快，日常短句翻譯夠用。';

  @override
  String get modelSummaryMinicpm1b => '同尺寸裡能力更強，長句、上下文和對話更穩。';

  @override
  String get modelSummaryQwen2b => '比 0.8B 明顯更能寫，長句、長文和多輪對話更從容。';

  @override
  String get modelSummaryHymt => '騰訊混元的翻譯專用模型，支援上百種語言，譯文更貼近原文；閒聊不如通用模型。';

  @override
  String get modelSummaryMinicpm2b => '2B 檔裡綜合能力最強，長上下文、複雜問答和程式碼都更穩。';

  @override
  String get modelSummaryGemma => '多語言能力強，中英互譯自然，但體積最大、載入也最慢。';
}
