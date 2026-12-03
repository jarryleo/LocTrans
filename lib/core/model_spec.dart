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
  static const List<ModelSpec> models = [qwen3_5_0_8b, minicpm5_1b];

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

  /// The model used until the user picks another one.
  static ModelSpec get defaultModel => models.first;

  /// The model with [id], or [defaultModel] when the stored id is unknown.
  static ModelSpec resolve(String? id) =>
      models.firstWhere((model) => model.id == id, orElse: () => defaultModel);
}
