// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get navTranslate => 'Traduzir';

  @override
  String get navChat => 'Conversa';

  @override
  String get navSettings => 'Configurações';

  @override
  String get startupFailedTitle => 'Não foi possível iniciar o LocTrans';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionDelete => 'Excluir';

  @override
  String get actionRetry => 'Tentar novamente';

  @override
  String get actionRedownload => 'Baixar novamente';

  @override
  String get actionDownload => 'Baixar';

  @override
  String get actionSwitch => 'Trocar';

  @override
  String get actionCopy => 'Copiar';

  @override
  String get actionCopied => 'Copiado';

  @override
  String get actionPaste => 'Colar';

  @override
  String get actionClear => 'Limpar';

  @override
  String get actionStop => 'Parar';

  @override
  String get actionSend => 'Enviar';

  @override
  String get actionReleaseMemory => 'Liberar memória';

  @override
  String get actionOpenSettings => 'Abrir configurações';

  @override
  String get actionNewChat => 'Nova conversa';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get settingsAppearanceSubtitle =>
      'Escolha as cores da interface. As mudanças valem na hora.';

  @override
  String get themeFollowSystem => 'Sistema';

  @override
  String get themeFollowSystemSubtitle =>
      'Usar o modo claro ou escuro do sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeLightSubtitle => 'Usar sempre a interface clara';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeDarkSubtitle => 'Usar sempre a interface escura';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSubtitle =>
      'Idioma da interface. As mudanças valem na hora.';

  @override
  String get languageSystem => 'Idioma do sistema';

  @override
  String get languageSystemSubtitle =>
      'Seguir o idioma definido neste dispositivo';

  @override
  String get settingsLoadMode => 'Carregamento do modelo';

  @override
  String get settingsLoadModeSubtitle =>
      'Onde o modelo é executado na memória. A mudança vale no próximo carregamento.';

  @override
  String get loadModeAuto => 'Automático (recomendado)';

  @override
  String get loadModeAutoSubtitle =>
      'Coloca na placa gráfica tantas camadas quantas cabem na memória livre e deixa o resto na CPU.';

  @override
  String get loadModeGpu => 'Aceleração GPU';

  @override
  String get loadModeGpuSubtitle =>
      'Prefere a placa gráfica: coloca nela tantas camadas quantas cabem e recorre à CPU quando nenhuma cabe.';

  @override
  String get loadModeCpu => 'Somente CPU';

  @override
  String get loadModeCpuSubtitle =>
      'Executa todas as camadas no processador. A opção mais lenta, mas funciona em qualquer máquina.';

  @override
  String get loadDeviceChecking => 'A verificar o hardware deste dispositivo…';

  @override
  String get loadDeviceNone =>
      'Nenhuma aceleração gráfica utilizável encontrada.';

  @override
  String loadDeviceGpu(String name, String free, String total) {
    return '$name · $free livres de $total';
  }

  @override
  String get loadDeviceGpuGeneric =>
      'A aceleração gráfica está disponível neste dispositivo.';

  @override
  String loadAdviceTitle(String mode) {
    return 'Recomendado: $mode';
  }

  @override
  String get loadAdviceNoGpu =>
      'O modelo só funciona de forma fiável na CPU aqui.';

  @override
  String get loadAdviceGpuFits =>
      'A memória livre da placa gráfica comporta o modelo inteiro, a aceleração GPU é a mais rápida.';

  @override
  String get loadAdvicePartialFit =>
      'A placa gráfica é pequena demais para o modelo inteiro; o modo automático mantém nela as camadas que cabem.';

  @override
  String get loadAdviceSharedMemory =>
      'O processador e a GPU partilham memória aqui, a aceleração GPU não ocupa memória extra.';

  @override
  String get loadAdviceGpuWeb =>
      'Este navegador oferece WebGPU, o modelo pode ser executado na placa gráfica.';

  @override
  String get loadAdviceUnknownGpu =>
      'A placa gráfica não indicou a sua memória; o modo automático ajusta-se ao carregar.';

  @override
  String get actionUseRecommended => 'Usar esta';

  @override
  String get switchLoadModeBusy =>
      'Está a ser gerada uma resposta. Tente novamente quando terminar.';

  @override
  String get stateReadyGpu => 'Carregado na memória · aceleração GPU';

  @override
  String get stateReadyCpuOnly => 'Carregado na memória · somente CPU';

  @override
  String get settingsModels => 'Modelos locais';

  @override
  String get settingsNoModels =>
      'Nenhum modelo baixado ainda. Escolha um e baixe.';

  @override
  String settingsModelsInstalled(int count, String size) {
    return 'Modelos baixados: $count · $size';
  }

  @override
  String get settingsModelsNote =>
      'Trocar de modelo libera primeiro a memória do modelo atual; o novo é carregado na próxima tradução ou conversa. Os arquivos ficam neste dispositivo e funcionam offline depois de baixados.';

  @override
  String get removeModelTitle => 'Excluir o arquivo do modelo?';

  @override
  String removeModelBody(String name, String size) {
    return 'O arquivo do modelo $name ($size) será excluído. Ele será baixado de novo quando necessário.';
  }

  @override
  String removeModelDone(String name) {
    return 'Arquivo do modelo $name excluído';
  }

  @override
  String get switchModelBusy =>
      'Uma resposta está sendo gerada. Tente trocar de modelo mais tarde.';

  @override
  String get modelInUse => 'Em uso';

  @override
  String modelApproxSize(String size) {
    return 'Cerca de $size';
  }

  @override
  String get removeModelTooltip => 'Excluir o arquivo do modelo baixado';

  @override
  String get stateChecking => 'Verificando os arquivos locais…';

  @override
  String get stateMissing => 'Não baixado';

  @override
  String get stateVerifying => 'Verificando a integridade do arquivo…';

  @override
  String stateDownloading(String detail) {
    return 'Baixando · $detail';
  }

  @override
  String get stateLoading => 'Carregando na memória…';

  @override
  String get stateAvailable => 'Baixado; carrega no primeiro uso';

  @override
  String get stateReady => 'Carregado na memória';

  @override
  String get stateReadyCpu =>
      'Carregado na memória · Memória gráfica insuficiente; executando na CPU';

  @override
  String get stateLoadFailed => 'Não foi possível carregar o modelo';

  @override
  String get stateDownloadFailed => 'Não foi possível baixar o modelo';

  @override
  String stateErrorDetail(String prefix, String error) {
    return '$prefix: $error';
  }

  @override
  String get stateUnknownError => 'Erro desconhecido';

  @override
  String get bannerChecking => 'Procurando um modelo local…';

  @override
  String get bannerNoModel => 'Ainda não há um modelo utilizável';

  @override
  String bannerNoModelDetail(String name, String size) {
    return '$name · cerca de $size. Escolha e baixe nas configurações.';
  }

  @override
  String get bannerVerifying => 'Verificando o modelo…';

  @override
  String get bannerDownloading => 'Baixando o modelo';

  @override
  String get bannerLoading => 'Carregando o modelo na memória…';

  @override
  String get bannerLoadFailed => 'Não foi possível carregar o modelo';

  @override
  String get bannerDownloadFailed => 'Não foi possível baixar o modelo';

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
  String get translateSourceLabel => 'Original';

  @override
  String get translateInputHint => 'Texto a traduzir…';

  @override
  String get translateAction => 'Traduzir';

  @override
  String get translatingLoading => 'Carregando o modelo…';

  @override
  String get resultTranslation => 'Tradução';

  @override
  String get resultDefinition => 'Verbete de dicionário';

  @override
  String get resultEmpty => 'A tradução aparecerá aqui';

  @override
  String get translating => 'Traduzindo…';

  @override
  String get truncatedNotice =>
      'A saída atingiu o limite de comprimento; a tradução pode estar incompleta';

  @override
  String get hintFirstLoad =>
      'O modelo é carregado na memória no primeiro uso. Um instante…';

  @override
  String get hintAutoToEnglish => 'Chinês detectado: traduzindo para inglês';

  @override
  String get hintAutoToEnglishWord =>
      'Chinês detectado: traduzindo para inglês, com verbete de dicionário';

  @override
  String get hintWordEntry =>
      'Uma única palavra detectada: pronúncia, classes gramaticais e exemplos bilíngues';

  @override
  String get hintChatBusy =>
      'Uma resposta está sendo gerada na conversa. Um instante.';

  @override
  String get hintFirstTranslation =>
      'A primeira tradução carrega o modelo, então demora um pouco mais';

  @override
  String modelLoaded(String name) {
    return '$name está na memória';
  }

  @override
  String modelLoadedCpu(String name) {
    return '$name está na memória (memória gráfica insuficiente; executando na CPU)';
  }

  @override
  String modelDownloaded(String name) {
    return '$name está baixado; carrega ao traduzir';
  }

  @override
  String get languageMenuTooltip => 'Escolher o idioma de destino';

  @override
  String get chatTitle => 'Conversa';

  @override
  String get chatEmptyTitle => 'Converse com o modelo local';

  @override
  String get chatEmptySubtitle =>
      'A conversa fica neste dispositivo. Não precisa de conexão.';

  @override
  String get chatInputHint => 'Envie uma mensagem ao modelo local…';

  @override
  String get chatStopTooltip => 'Parar a geração';

  @override
  String get chatCopyTooltip => 'Clique para copiar';

  @override
  String get chatSuggestion1 => 'Apresente-se em uma frase';

  @override
  String get chatSuggestion2 =>
      'Explique o aprendizado de máquina em palavras simples';

  @override
  String get chatSuggestion3 => 'Recomende três romances de ficção científica';

  @override
  String get chatSuggestion4 => 'Escreva um poema curto sobre o outono';

  @override
  String get chatNotReady => 'O modelo não está pronto';

  @override
  String get chatEmptyReply => 'O modelo não retornou nada';

  @override
  String get dictionaryExample => 'ex.';

  @override
  String get dictionaryTranslation => 'trad.';

  @override
  String get modelSummaryQwen08b =>
      'O menor e mais rápido de baixar; suficiente para frases curtas do dia a dia.';

  @override
  String get modelSummaryMinicpm1b =>
      'Mais capaz neste tamanho; mais estável em frases longas, contexto e conversa.';

  @override
  String get modelSummaryQwen2b =>
      'Claramente melhor para escrever que o 0.8B; mais espaço para textos longos e conversas de vários turnos.';

  @override
  String get modelSummaryHymt =>
      'Modelo só de tradução da Tencent Hunyuan, com centenas de idiomas e traduções mais próximas do original; mais fraco em conversa informal.';

  @override
  String get modelSummaryMinicpm2b =>
      'O mais completo da classe 2B: contexto longo, perguntas complexas e código.';

  @override
  String get modelSummaryGemma =>
      'Forte capacidade multilíngue e tradução natural chinês-inglês, mas é o maior e o mais lento para carregar.';
}
