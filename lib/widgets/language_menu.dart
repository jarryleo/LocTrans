import 'package:flutter/material.dart';

import '../core/languages.dart';
import '../l10n/app_localizations.dart';

/// A pill that shows the target language and lists the others to pick from.
class LanguageMenu extends StatelessWidget {
  const LanguageMenu({super.key, required this.value, required this.onChanged});

  final TargetLanguage value;
  final ValueChanged<TargetLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 48,
      child: Material(
        color: theme.cardTheme.color,
        shape: StadiumBorder(
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: PopupMenuButton<TargetLanguage>(
          tooltip: l10n.languageMenuTooltip,
          position: PopupMenuPosition.over,
          onSelected: onChanged,
          itemBuilder: (context) => [
            for (final language in TargetLanguage.values)
              PopupMenuItem(
                value: language,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 28,
                      child: language == value
                          ? Icon(Icons.check_rounded, size: 20, color: scheme.primary)
                          : null,
                    ),
                    Text(language.label, style: const TextStyle(fontSize: 15)),
                  ],
                ),
              ),
          ],
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.language_rounded, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  value.label,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: scheme.onSurface),
                ),
                const SizedBox(width: 2),
                Icon(Icons.unfold_more_rounded, size: 18, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
