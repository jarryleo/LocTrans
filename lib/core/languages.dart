/// A language the translation can target.
enum TargetLanguage {
  chinese('中文', 'Simplified Chinese'),
  english('英语', 'English'),
  japanese('日语', 'Japanese'),
  korean('韩语', 'Korean'),
  french('法语', 'French'),
  german('德语', 'German'),
  spanish('西班牙语', 'Spanish'),
  portuguese('葡萄牙语', 'Portuguese'),
  italian('意大利语', 'Italian'),
  russian('俄语', 'Russian'),
  arabic('阿拉伯语', 'Arabic'),
  thai('泰语', 'Thai'),
  vietnamese('越南语', 'Vietnamese'),
  indonesian('印尼语', 'Indonesian');

  const TargetLanguage(this.label, this.promptName);

  /// Name shown in the language menu.
  final String label;

  /// Name used in the prompt. The model follows English names most reliably.
  final String promptName;

  /// Restores a value persisted by [name], falling back to [chinese].
  static TargetLanguage fromName(String? name) =>
      values.firstWhere((language) => language.name == name, orElse: () => chinese);
}
