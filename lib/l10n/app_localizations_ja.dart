// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get navTranslate => '翻訳';

  @override
  String get navChat => 'チャット';

  @override
  String get navSettings => '設定';

  @override
  String get startupFailedTitle => 'LocTrans を起動できませんでした';

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get actionDelete => '削除';

  @override
  String get actionRetry => '再試行';

  @override
  String get actionRedownload => '再ダウンロード';

  @override
  String get actionDownload => 'ダウンロード';

  @override
  String get actionSwitch => '切り替え';

  @override
  String get actionCopy => 'コピー';

  @override
  String get actionCopied => 'コピーしました';

  @override
  String get actionPaste => '貼り付け';

  @override
  String get actionClear => 'クリア';

  @override
  String get actionStop => '停止';

  @override
  String get actionSend => '送信';

  @override
  String get actionReleaseMemory => 'メモリを解放';

  @override
  String get actionOpenSettings => '設定を開く';

  @override
  String get actionNewChat => '新しいチャット';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsAppearance => '外観';

  @override
  String get settingsAppearanceSubtitle => '画面の配色を選択します。変更はすぐに反映されます。';

  @override
  String get themeFollowSystem => 'システムに合わせる';

  @override
  String get themeFollowSystemSubtitle => 'システムのライト・ダーク設定に合わせます';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeLightSubtitle => '常にライトの画面を使います';

  @override
  String get themeDark => 'ダーク';

  @override
  String get themeDarkSubtitle => '常にダークの画面を使います';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsLanguageSubtitle => '表示言語を選択します。変更はすぐに反映されます。';

  @override
  String get languageSystem => 'システムの言語';

  @override
  String get languageSystemSubtitle => 'この端末の言語設定に合わせます';

  @override
  String get settingsLoadMode => 'モデルの読み込み';

  @override
  String get settingsLoadModeSubtitle =>
      'モデルをどのハードウェアで動かすかを選びます。次回の読み込み時に反映されます。';

  @override
  String get loadModeAuto => '自動（推奨）';

  @override
  String get loadModeAutoSubtitle =>
      '空きビデオメモリに収まる範囲でできるだけ多くの層を GPU に置き、残りは CPU に残します。';

  @override
  String get loadModeGpu => 'GPU アクセラレーション';

  @override
  String get loadModeGpuSubtitle =>
      'GPU を優先し、空きメモリに収まるだけの層を置きます。1 層も収まらないときは CPU に切り替えます。';

  @override
  String get loadModeCpu => 'CPU のみ';

  @override
  String get loadModeCpuSubtitle => 'すべての層を CPU で実行します。最も遅い選択肢ですが、どの環境でも動きます。';

  @override
  String get loadDeviceChecking => 'この端末のハードウェアを確認しています…';

  @override
  String get loadDeviceNone => '利用できる GPU アクセラレーションが見つかりません。';

  @override
  String loadDeviceGpu(String name, String free, String total) {
    return '$name · 空き $free / 全体 $total';
  }

  @override
  String get loadDeviceGpuGeneric => 'この端末では GPU アクセラレーションを利用できます。';

  @override
  String loadAdviceTitle(String mode) {
    return '推奨：$mode';
  }

  @override
  String get loadAdviceNoGpu => 'この環境では CPU でのみ安定して動作します。';

  @override
  String get loadAdviceGpuFits => 'GPU の空きメモリにモデル全体が収まるため、GPU アクセラレーションが最速です。';

  @override
  String get loadAdvicePartialFit =>
      'GPU のメモリがモデル全体には足りません。自動モードでは収まる分の層を GPU に置きます。';

  @override
  String get loadAdviceSharedMemory =>
      'この端末は CPU と GPU でメモリを共有するため、GPU に任せても余分なメモリを使いません。';

  @override
  String get loadAdviceGpuWeb => 'このブラウザは WebGPU に対応しており、モデルを GPU で実行できます。';

  @override
  String get loadAdviceUnknownGpu => 'GPU がメモリ量を報告しませんでした。自動モードが読み込み時に合わせます。';

  @override
  String get actionUseRecommended => 'この設定を使う';

  @override
  String get switchLoadModeBusy => '応答を生成中です。完了してから切り替えてください。';

  @override
  String get stateReadyGpu => 'メモリに読み込み済み · GPU アクセラレーション';

  @override
  String get stateReadyCpuOnly => 'メモリに読み込み済み · CPU のみ';

  @override
  String get settingsModels => 'ローカルモデル';

  @override
  String get settingsNoModels => 'ダウンロード済みのモデルがありません。まずモデルを選んでダウンロードしてください。';

  @override
  String settingsModelsInstalled(int count, String size) {
    return 'ダウンロード済み $count 件・約 $size';
  }

  @override
  String get settingsModelsNote =>
      'モデルを切り替えると、現在のモデルのメモリが解放され、次回の翻訳またはチャット時に新しいモデルが読み込まれます。モデルファイルは端末内に保存され、ダウンロード後はオフラインで使えます。';

  @override
  String get removeModelTitle => 'モデルファイルを削除しますか？';

  @override
  String removeModelBody(String name, String size) {
    return '$name のモデルファイル（$size）を削除します。必要になると再ダウンロードします。';
  }

  @override
  String removeModelDone(String name) {
    return '$name のモデルファイルを削除しました';
  }

  @override
  String get switchModelBusy => '応答を生成中です。モデルの切り替えはしばらくお待ちください。';

  @override
  String get modelInUse => '使用中';

  @override
  String modelApproxSize(String size) {
    return '約 $size';
  }

  @override
  String get removeModelTooltip => 'ダウンロード済みのモデルファイルを削除';

  @override
  String get stateChecking => 'ローカルファイルを確認中…';

  @override
  String get stateMissing => '未ダウンロード';

  @override
  String get stateVerifying => 'ファイルを検証中…';

  @override
  String stateDownloading(String detail) {
    return 'ダウンロード中 · $detail';
  }

  @override
  String get stateLoading => 'メモリに読み込み中…';

  @override
  String get stateAvailable => 'ダウンロード済み。初回利用時に読み込みます';

  @override
  String get stateReady => 'メモリに読み込み済み';

  @override
  String get stateReadyCpu => 'メモリに読み込み済み · ビデオメモリ不足のため CPU で実行';

  @override
  String get stateLoadFailed => 'モデルの読み込みに失敗しました';

  @override
  String get stateDownloadFailed => 'モデルのダウンロードに失敗しました';

  @override
  String stateErrorDetail(String prefix, String error) {
    return '$prefix：$error';
  }

  @override
  String get stateUnknownError => '不明なエラー';

  @override
  String get bannerChecking => 'ローカルモデルを確認中…';

  @override
  String get bannerNoModel => '利用できるモデルがありません';

  @override
  String bannerNoModelDetail(String name, String size) {
    return '$name · 約 $size。設定ページで選択してダウンロードしてください。';
  }

  @override
  String get bannerVerifying => 'モデルを検証中…';

  @override
  String get bannerDownloading => 'モデルをダウンロード中';

  @override
  String get bannerLoading => 'モデルをメモリに読み込み中…';

  @override
  String get bannerLoadFailed => 'モデルの読み込みに失敗しました';

  @override
  String get bannerDownloadFailed => 'モデルのダウンロードに失敗しました';

  @override
  String downloadRemaining(String time) {
    return '残り $time';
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
  String get translateInputHint => '翻訳するテキストを入力…';

  @override
  String get translateAction => '翻訳';

  @override
  String get translatingLoading => 'モデルを読み込み中…';

  @override
  String get resultTranslation => '訳文';

  @override
  String get resultDefinition => '辞書';

  @override
  String get resultEmpty => '訳文はここに表示されます';

  @override
  String get translating => '翻訳中…';

  @override
  String get truncatedNotice => '出力が長さ上限に達したため、訳文が不完全な可能性があります';

  @override
  String get hintFirstLoad => '初回利用時はモデルをメモリに読み込むため、しばらくお待ちください…';

  @override
  String get hintAutoToEnglish => '中国語を検出しました。英語に翻訳します';

  @override
  String get hintAutoToEnglishWord => '中国語を検出しました。英語に翻訳し、辞書形式で意味を表示します';

  @override
  String get hintWordEntry => '単語として認識されました。読み方・品詞・対訳例を辞書形式で表示します';

  @override
  String get hintChatBusy => 'チャットページで応答を生成中です。しばらくお待ちください。';

  @override
  String get hintFirstTranslation => '初回の翻訳ではモデルの読み込みが必要なため、少し時間がかかります';

  @override
  String modelLoaded(String name) {
    return '$name はメモリに読み込み済みです';
  }

  @override
  String modelLoadedCpu(String name) {
    return '$name はメモリに読み込み済みです（ビデオメモリ不足のため CPU で実行）';
  }

  @override
  String modelDownloaded(String name) {
    return '$name はダウンロード済みです。翻訳時に読み込みます';
  }

  @override
  String get languageMenuTooltip => '翻訳先の言語を選択';

  @override
  String get chatTitle => 'チャット';

  @override
  String get chatEmptyTitle => 'ローカルモデルと話す';

  @override
  String get chatEmptySubtitle => '会話は端末内で完結し、ネットワークは不要です';

  @override
  String get chatInputHint => 'ローカルモデルにメッセージを送る…';

  @override
  String get chatStopTooltip => '生成を停止';

  @override
  String get chatCopyTooltip => 'クリックでコピー';

  @override
  String get chatSuggestion1 => '自己紹介を一文で';

  @override
  String get chatSuggestion2 => '機械学習をわかりやすく説明して';

  @override
  String get chatSuggestion3 => 'SF 小説を 3 冊おすすめして';

  @override
  String get chatSuggestion4 => '秋について短い詩を書いて';

  @override
  String get chatNotReady => 'モデルの準備ができていません';

  @override
  String get chatEmptyReply => 'モデルから応答がありません';

  @override
  String get dictionaryExample => '例';

  @override
  String get dictionaryTranslation => '訳';

  @override
  String get modelSummaryQwen08b => '最小かつ最も速くダウンロードでき、日常の短い文の翻訳に十分です。';

  @override
  String get modelSummaryMinicpm1b => '同じサイズの中では能力が高く、長い文・文脈・会話がより安定します。';

  @override
  String get modelSummaryQwen2b => '0.8B より明確に文章力が高く、長文や多ターンの会話に向いています。';

  @override
  String get modelSummaryHymt =>
      'Tencent Hunyuan の翻訳専用モデル。100 以上の言語に対応し、原文に近い訳文を得意としますが、会話は汎用モデルに劣ります。';

  @override
  String get modelSummaryMinicpm2b => '2B クラスで総合力が最も高く、長い文脈・複雑な質問・コードに強いです。';

  @override
  String get modelSummaryGemma => '多言語能力が高く中英翻訳が自然ですが、サイズが最大で読み込みも最も遅いです。';
}
