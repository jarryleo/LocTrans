import 'package:llamadart/llamadart.dart';

/// The one model LocTrans runs, and where it comes from.
abstract final class ModelSpec {
  static const String displayName = 'Qwen3.5-0.8B';

  /// `resolve` redirects to the file itself. The `file/view` page on the same
  /// host is HTML, so it must not be used as a download address.
  static const String downloadUrl =
      'https://modelscope.cn/models/unsloth/Qwen3.5-0.8B-GGUF/resolve/master/Qwen3.5-0.8B-Q4_K_M.gguf';

  /// Size of the GGUF file in bytes, as the download host reports it.
  static const int sizeBytes = 532517120;

  /// SHA-256 of the file. Every download is checked against it.
  static const String sha256 =
      'bd258782e35f7f458f8aced1adc053e6e92e89bc735ba3be89d38a06121dc517';

  static ModelSource get source => ModelSource.parse(downloadUrl);
}
