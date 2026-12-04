/// A language the translation can target.
enum TargetLanguage {
  chinese('中文', 'Simplified Chinese'),
  english('English', 'English'),
  japanese('日本語', 'Japanese'),
  korean('한국어', 'Korean'),
  french('Français', 'French'),
  german('Deutsch', 'German'),
  spanish('Español', 'Spanish'),
  portuguese('Português', 'Portuguese'),
  italian('Italiano', 'Italian'),
  russian('Русский', 'Russian'),
  arabic('العربية', 'Arabic'),
  thai('ไทย', 'Thai'),
  vietnamese('Tiếng Việt', 'Vietnamese'),
  indonesian('Bahasa Indonesia', 'Indonesian');

  const TargetLanguage(this.label, this.promptName);

  /// Name shown in the language menu, written in the language itself so the
  /// menu stays readable whatever the interface language is.
  final String label;

  /// Name used in the prompt. The model follows English names most reliably.
  final String promptName;

  /// Restores a value persisted by [name], falling back to [chinese].
  static TargetLanguage fromName(String? name) =>
      values.firstWhere((language) => language.name == name, orElse: () => chinese);
}
