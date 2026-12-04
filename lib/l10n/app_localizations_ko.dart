// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get navTranslate => '번역';

  @override
  String get navChat => '대화';

  @override
  String get navSettings => '설정';

  @override
  String get startupFailedTitle => 'LocTrans을 시작할 수 없습니다';

  @override
  String get actionCancel => '취소';

  @override
  String get actionDelete => '삭제';

  @override
  String get actionRetry => '다시 시도';

  @override
  String get actionRedownload => '다시 다운로드';

  @override
  String get actionDownload => '다운로드';

  @override
  String get actionSwitch => '전환';

  @override
  String get actionCopy => '복사';

  @override
  String get actionCopied => '복사됨';

  @override
  String get actionPaste => '붙여넣기';

  @override
  String get actionClear => '지우기';

  @override
  String get actionStop => '중지';

  @override
  String get actionSend => '보내기';

  @override
  String get actionReleaseMemory => '메모리 해제';

  @override
  String get actionOpenSettings => '설정 열기';

  @override
  String get actionNewChat => '새 대화';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsAppearance => '모양';

  @override
  String get settingsAppearanceSubtitle => '인터페이스 색상을 선택합니다. 변경 사항은 즉시 적용됩니다.';

  @override
  String get themeFollowSystem => '시스템 설정 따르기';

  @override
  String get themeFollowSystemSubtitle => '시스템의 밝게/어둡게 설정을 따릅니다';

  @override
  String get themeLight => '밝게';

  @override
  String get themeLightSubtitle => '항상 밝은 인터페이스를 사용합니다';

  @override
  String get themeDark => '어둡게';

  @override
  String get themeDarkSubtitle => '항상 어두운 인터페이스를 사용합니다';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsLanguageSubtitle => '인터페이스 언어를 선택합니다. 변경 사항은 즉시 적용됩니다.';

  @override
  String get languageSystem => '시스템 언어';

  @override
  String get languageSystemSubtitle => '이 기기의 언어 설정을 따릅니다';

  @override
  String get settingsLoadMode => '모델 로딩';

  @override
  String get settingsLoadModeSubtitle =>
      '모델을 어떤 하드웨어에서 실행할지 선택합니다. 다음 로딩부터 적용됩니다.';

  @override
  String get loadModeAuto => '자동 (권장)';

  @override
  String get loadModeAutoSubtitle =>
      '여유 그래픽 메모리에 들어가는 만큼 레이어를 GPU에 올리고 나머지는 CPU에 남깁니다.';

  @override
  String get loadModeGpu => 'GPU 가속';

  @override
  String get loadModeGpuSubtitle =>
      'GPU를 우선해 여유 메모리에 들어가는 만큼 레이어를 올리고, 한 레이어도 들어가지 않으면 CPU로 전환합니다.';

  @override
  String get loadModeCpu => 'CPU만 사용';

  @override
  String get loadModeCpuSubtitle =>
      '모든 레이어를 CPU에서 실행합니다. 가장 느리지만 어느 기기에서나 동작합니다.';

  @override
  String get loadDeviceChecking => '이 기기의 하드웨어를 확인하는 중…';

  @override
  String get loadDeviceNone => '사용할 수 있는 GPU 가속을 찾지 못했습니다.';

  @override
  String loadDeviceGpu(String name, String free, String total) {
    return '$name · 여유 $free / 전체 $total';
  }

  @override
  String get loadDeviceGpuGeneric => '이 기기에서 GPU 가속을 사용할 수 있습니다.';

  @override
  String loadAdviceTitle(String mode) {
    return '권장: $mode';
  }

  @override
  String get loadAdviceNoGpu => '이 환경에서는 CPU에서만 안정적으로 동작합니다.';

  @override
  String get loadAdviceGpuFits => 'GPU 여유 메모리에 모델 전체가 들어가므로 GPU 가속이 가장 빠릅니다.';

  @override
  String get loadAdvicePartialFit =>
      'GPU 메모리가 모델 전체를 담지 못합니다. 자동 모드가 들어가는 레이어만 GPU에 올립니다.';

  @override
  String get loadAdviceSharedMemory =>
      '이 기기는 CPU와 GPU가 메모리를 공유하므로 GPU로 넘겨도 추가 메모리를 쓰지 않습니다.';

  @override
  String get loadAdviceGpuWeb => '이 브라우저는 WebGPU를 지원해 모델을 GPU에서 실행할 수 있습니다.';

  @override
  String get loadAdviceUnknownGpu =>
      'GPU가 메모리 크기를 알리지 않았습니다. 자동 모드가 로딩할 때 맞춥니다.';

  @override
  String get actionUseRecommended => '이 설정 사용';

  @override
  String get switchLoadModeBusy => '응답을 생성하는 중입니다. 끝난 뒤에 다시 시도하세요.';

  @override
  String get stateReadyGpu => '메모리에 로드됨 · GPU 가속';

  @override
  String get stateReadyCpuOnly => '메모리에 로드됨 · CPU만 사용';

  @override
  String get settingsModels => '로컬 모델';

  @override
  String get settingsNoModels => '아직 다운로드한 모델이 없습니다. 먼저 하나를 골라 다운로드하세요.';

  @override
  String settingsModelsInstalled(int count, String size) {
    return '다운로드됨 $count개 · 약 $size';
  }

  @override
  String get settingsModelsNote =>
      '모델을 전환하면 현재 모델이 차지한 메모리를 먼저 해제하고, 다음 번역이나 대화 때 새 모델을 불러옵니다. 모델 파일은 기기에 저장되며, 다운로드 후에는 오프라인으로 사용할 수 있습니다.';

  @override
  String get removeModelTitle => '모델 파일을 삭제할까요?';

  @override
  String removeModelBody(String name, String size) {
    return '$name 모델 파일($size)을 삭제합니다. 필요할 때 다시 다운로드합니다.';
  }

  @override
  String removeModelDone(String name) {
    return '$name 모델 파일을 삭제했습니다';
  }

  @override
  String get switchModelBusy => '응답을 생성 중입니다. 잠시 후 모델을 전환해 주세요.';

  @override
  String get modelInUse => '사용 중';

  @override
  String modelApproxSize(String size) {
    return '약 $size';
  }

  @override
  String get removeModelTooltip => '다운로드한 모델 파일 삭제';

  @override
  String get stateChecking => '로컬 파일 확인 중…';

  @override
  String get stateMissing => '다운로드 안 됨';

  @override
  String get stateVerifying => '파일 무결성 검사 중…';

  @override
  String stateDownloading(String detail) {
    return '다운로드 중 · $detail';
  }

  @override
  String get stateLoading => '메모리로 불러오는 중…';

  @override
  String get stateAvailable => '다운로드됨 · 처음 사용할 때 메모리로 불러옵니다';

  @override
  String get stateReady => '메모리에 로드됨';

  @override
  String get stateReadyCpu => '메모리에 로드됨 · 그래픽 메모리가 부족해 CPU로 실행';

  @override
  String get stateLoadFailed => '모델을 불러오지 못했습니다';

  @override
  String get stateDownloadFailed => '모델을 다운로드하지 못했습니다';

  @override
  String stateErrorDetail(String prefix, String error) {
    return '$prefix: $error';
  }

  @override
  String get stateUnknownError => '알 수 없는 오류';

  @override
  String get bannerChecking => '로컬 모델 확인 중…';

  @override
  String get bannerNoModel => '사용할 수 있는 모델이 없습니다';

  @override
  String bannerNoModelDetail(String name, String size) {
    return '$name · 약 $size. 설정 페이지에서 선택해 다운로드하세요.';
  }

  @override
  String get bannerVerifying => '모델 검사 중…';

  @override
  String get bannerDownloading => '모델 다운로드 중';

  @override
  String get bannerLoading => '모델을 메모리로 불러오는 중…';

  @override
  String get bannerLoadFailed => '모델을 불러오지 못했습니다';

  @override
  String get bannerDownloadFailed => '모델을 다운로드하지 못했습니다';

  @override
  String downloadRemaining(String time) {
    return '$time 남음';
  }

  @override
  String durationSeconds(int seconds) {
    return '$seconds초';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes분 $seconds초';
  }

  @override
  String get translateSourceLabel => '원문';

  @override
  String get translateInputHint => '번역할 텍스트를 입력…';

  @override
  String get translateAction => '번역';

  @override
  String get translatingLoading => '모델 불러오는 중…';

  @override
  String get resultTranslation => '번역문';

  @override
  String get resultDefinition => '사전 풀이';

  @override
  String get resultEmpty => '번역문이 여기에 표시됩니다';

  @override
  String get translating => '번역 중…';

  @override
  String get truncatedNotice => '출력이 길이 한도에 도달해 번역문이 불완전할 수 있습니다';

  @override
  String get hintFirstLoad => '첫 사용에는 모델을 메모리로 불러와야 합니다. 잠시만 기다려 주세요…';

  @override
  String get hintAutoToEnglish => '중국어가 감지되어 영어로 번역합니다';

  @override
  String get hintAutoToEnglishWord => '중국어가 감지되어 영어로 번역하고 사전 풀이를 제공합니다';

  @override
  String get hintWordEntry => '단어 하나로 인식되어 발음, 품사, 예문 쌍을 사전 형식으로 제공합니다';

  @override
  String get hintChatBusy => '대화 페이지에서 응답을 생성 중입니다. 잠시만 기다려 주세요.';

  @override
  String get hintFirstTranslation => '첫 번역은 모델을 먼저 불러와서 조금 더 걸립니다';

  @override
  String modelLoaded(String name) {
    return '$name이(가) 메모리에 로드됨';
  }

  @override
  String modelLoadedCpu(String name) {
    return '$name이(가) 메모리에 로드됨 (그래픽 메모리 부족으로 CPU 사용)';
  }

  @override
  String modelDownloaded(String name) {
    return '$name이(가) 다운로드됨 · 번역할 때 메모리로 불러옵니다';
  }

  @override
  String get languageMenuTooltip => '대상 언어 선택';

  @override
  String get chatTitle => '대화';

  @override
  String get chatEmptyTitle => '로컬 모델과 대화하기';

  @override
  String get chatEmptySubtitle => '대화는 기기에서만 이루어지며 네트워크가 필요 없습니다';

  @override
  String get chatInputHint => '로컬 모델에 메시지 보내기…';

  @override
  String get chatStopTooltip => '생성 중지';

  @override
  String get chatCopyTooltip => '클릭하여 복사';

  @override
  String get chatSuggestion1 => '한 문장으로 자기소개 해 줘';

  @override
  String get chatSuggestion2 => '머신러닝을 쉬운 말로 설명해 줘';

  @override
  String get chatSuggestion3 => 'SF 소설 세 권을 추천해 줘';

  @override
  String get chatSuggestion4 => '가을에 관한 짧은 시를 써 줘';

  @override
  String get chatNotReady => '모델이 준비되지 않았습니다';

  @override
  String get chatEmptyReply => '모델이 응답을 반환하지 않았습니다';

  @override
  String get dictionaryExample => '예';

  @override
  String get dictionaryTranslation => '역';

  @override
  String get modelSummaryQwen08b =>
      '크기가 가장 작고 다운로드가 가장 빠르며, 일상적인 짧은 문장 번역에 충분합니다.';

  @override
  String get modelSummaryMinicpm1b =>
      '같은 크기에서 성능이 더 좋고 긴 문장, 문맥, 대화가 더 안정적입니다.';

  @override
  String get modelSummaryQwen2b =>
      '0.8B보다 글쓰기 능력이 확실히 좋아 긴 글과 여러 턴의 대화에 여유가 있습니다.';

  @override
  String get modelSummaryHymt =>
      'Tencent Hunyuan의 번역 전용 모델로 수백 개 언어를 지원하고 원문에 가까운 번역을 제공하지만, 잡담은 범용 모델보다 약합니다.';

  @override
  String get modelSummaryMinicpm2b =>
      '2B 등급에서 종합 능력이 가장 뛰어나며 긴 문맥, 복잡한 질문, 코드에 강합니다.';

  @override
  String get modelSummaryGemma =>
      '다국어 능력이 강하고 중영 번역이 자연스럽지만 크기가 가장 크고 로드도 가장 느립니다.';
}
