import 'package:llamadart/llamadart.dart';

/// One model LocTrans can run: where its file comes from and how to check it.
class ModelSpec {
  const ModelSpec({
    required this.id,
    required this.displayName,
    required this.parameterSize,
    required this.quantization,
    required this.summary,
    required this.url,
    required this.sizeBytes,
    required this.sha256,
  });

  /// Stable key of this model, saved with the user's choice. Do not rename it:
  /// a renamed key loses the remembered selection of everyone who had it.
  final String id;

  /// Name shown in the app.
  final String displayName;

  /// Size of the model's parameters, such as "0.8B".
  final String parameterSize;

  /// Quantization of the file, such as "Q4_K_M".
  final String quantization;

  /// One line on what this model is good at, shown in settings.
  final String summary;

  /// The GGUF file's download address.
  ///
  /// This must be the file itself: the `file/view` page on the same host is
  /// HTML, so `resolve` is the address to use.
  final String url;

  /// Size of the GGUF file in bytes, as the download host reports it.
  final int sizeBytes;

  /// SHA-256 of the file. Every download is checked against it.
  final String sha256;

  /// Where [LlamaEngine] gets the file from.
  ModelSource get source => ModelSource.parse(url);
}

/// The models the app offers, in the order settings lists them.
abstract final class ModelCatalog {
  /// To offer another model, add a [ModelSpec] to this list. Everything else
  /// follows: the settings page, the remembered choice, and the download UI.
  static const List<ModelSpec> models = [
    qwen3_5_0_8b,
    minicpm5_1b,
    qwen3_5_2b,
    hyMt3Small,
    minicpm5_2b,
    gemma4E2b,
  ];

  static const ModelSpec qwen3_5_0_8b = ModelSpec(
    id: 'qwen3.5-0.8b-q4km',
    displayName: 'Qwen3.5-0.8B',
    parameterSize: '0.8B',
    quantization: 'Q4_K_M',
    summary: '体积最小、下载最快，日常短句翻译够用。',
    url: 'https://modelscope.cn/models/unsloth/Qwen3.5-0.8B-GGUF/resolve/master/'
        'Qwen3.5-0.8B-Q4_K_M.gguf',
    sizeBytes: 532517120,
    sha256: 'bd258782e35f7f458f8aced1adc053e6e92e89bc735ba3be89d38a06121dc517',
  );

  static const ModelSpec minicpm5_1b = ModelSpec(
    id: 'minicpm5-1b-q4km',
    displayName: 'MiniCPM5-1B',
    parameterSize: '1B',
    quantization: 'Q4_K_M',
    summary: '同尺寸里能力更强，长句、上下文和对话更稳。',
    url: 'https://modelscope.cn/models/OpenBMB/MiniCPM5-1B-GGUF/resolve/master/'
        'MiniCPM5-1B-Q4_K_M.gguf',
    sizeBytes: 688065920,
    sha256: '81b64d05a23b17b34c475f42b3e72fbde62d4b92cc34541f7a8031d0752deafa',
  );

  static const ModelSpec qwen3_5_2b = ModelSpec(
    id: 'qwen3.5-2b-q4km',
    displayName: 'Qwen3.5-2B',
    parameterSize: '2B',
    quantization: 'Q4_K_M',
    summary: '比 0.8B 明显更能写，长句、长文和多轮对话更从容。',
    url: 'https://modelscope.cn/models/unsloth/Qwen3.5-2B-GGUF/resolve/master/'
        'Qwen3.5-2B-Q4_K_M.gguf',
    sizeBytes: 1280835840,
    sha256: 'aaf42c8b7c3cab2bf3d69c355048d4a0ee9973d48f16c731c0520ee914699223',
  );

  /// Hy-MT3-1.8B: a translation-only model from Tencent Hunyuan. Its prompt
  /// wants the target language stated plainly and no extra commentary, which
  /// is what `translator.dart` asks for; small talk is not its job.
  static const ModelSpec hyMt3Small = ModelSpec(
    id: 'hy-mt3-1.8b-q4km',
    displayName: 'Hy-MT3-1.8B',
    parameterSize: '1.8B',
    quantization: 'Q4_K_M',
    summary: '腾讯混元的翻译专用模型，支持上百种语言，译文更贴近原文；闲聊不如通用模型。',
    url: 'https://modelscope.cn/models/Tencent-Hunyuan/Hy-MT3-1.8B-GGUF/resolve/master/'
        'Hy-MT3-1.8B-Q4_K_M.gguf',
    sizeBytes: 1348432160,
    sha256: 'bae6e591103654ff43ef0de7d1492f6e6df1f955505f6bb2cc52e86fc399a942',
  );

  static const ModelSpec minicpm5_2b = ModelSpec(
    id: 'minicpm5-2b-q4km',
    displayName: 'MiniCPM5-2B',
    parameterSize: '2B',
    quantization: 'Q4_K_M',
    summary: '2B 档里综合能力最强，长上下文、复杂问答和代码都更稳。',
    url: 'https://modelscope.cn/models/OpenBMB/MiniCPM5-2B-gguf/resolve/master/'
        'MiniCPM5-2B-Q4_K_M.gguf',
    sizeBytes: 1561318368,
    sha256: 'ec2d5801640099e97d8d7e8003ad4d81f336e757811f03a26173dddf386602fd',
  );

  static const ModelSpec gemma4E2b = ModelSpec(
    id: 'gemma4-e2b-it-q4km',
    displayName: 'Gemma 4 E2B',
    parameterSize: '2B',
    quantization: 'Q4_K_M',
    summary: '多语言能力强，中英互译自然，但体积最大、加载也最慢。',
    url: 'https://modelscope.cn/models/unsloth/gemma-4-E2B-it-GGUF/resolve/master/'
        'gemma-4-E2B-it-Q4_K_M.gguf',
    sizeBytes: 3106738272,
    sha256: '740185b21d22ceb83a11c3aa62ad5842ef32c70f6096d756bbee85a1e4ec34b8',
  );

  /// The models ordered from the smallest file up, which is how settings lists
  /// them: the quick download stays on top as the catalogue grows.
  static List<ModelSpec> get bySize =>
      [...models]..sort((a, b) => a.sizeBytes.compareTo(b.sizeBytes));

  /// The model used until the user picks another one.
  static ModelSpec get defaultModel => models.first;

  /// The model with [id], or [defaultModel] when the stored id is unknown.
  static ModelSpec resolve(String? id) =>
      models.firstWhere((model) => model.id == id, orElse: () => defaultModel);
}
