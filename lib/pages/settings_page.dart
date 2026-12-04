import 'dart:async';

import 'package:flutter/material.dart';

import '../app_services.dart';
import '../core/app_language.dart';
import '../core/format.dart';
import '../core/load_mode.dart';
import '../core/model_service.dart';
import '../core/model_spec.dart';
import '../core/page_navigation.dart';
import '../core/settings_controller.dart';
import '../l10n/app_localizations.dart';
import '../widgets/page_frame.dart';

/// Settings: which model runs, and how the app looks.
///
/// Models are listed from [ModelCatalog], so adding one there is enough to
/// offer it here.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.services});

  final AppServices services;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final Listenable _changes;

  AppServices get _services => widget.services;

  @override
  void initState() {
    super.initState();
    _changes = Listenable.merge([_services.model, _services.settings]);
    _services.pages.addListener(_onPageChanged);
    // A page opened directly on settings still needs the hardware report.
    if (_services.pages.page == PageNavigation.settings) {
      unawaited(_services.model.probeDevice());
    }
  }

  @override
  void dispose() {
    _services.pages.removeListener(_onPageChanged);
    super.dispose();
  }

  /// A model deleted outside the app is noticed when the page is opened again.
  void _onPageChanged() {
    if (_services.pages.page != PageNavigation.settings) return;
    unawaited(_services.model.refreshInstalled());
    unawaited(_services.model.probeDevice());
  }

  /// Changes where the model runs, refusing while a reply streams.
  Future<void> _setLoadMode(LoadMode mode) async {
    final l10n = AppLocalizations.of(context);
    if (_services.model.isGenerating) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.switchLoadModeBusy)));
      return;
    }
    await _services.selectLoadMode(mode);
  }

  Future<void> _select(ModelSpec spec) async {
    final switched = await _services.selectModel(spec);
    if (switched || !mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).switchModelBusy)));
  }

  /// Switches to [spec] when needed, then downloads it.
  Future<void> _download(ModelSpec spec) async {
    final model = _services.model;
    if (model.model.id != spec.id && !await _services.selectModel(spec)) {
      return;
    }
    await model.download();
  }

  Future<void> _confirmRemove(ModelSpec spec) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.removeModelTitle),
        content: Text(l10n.removeModelBody(spec.displayName, formatBytes(spec.sizeBytes))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _services.model.removeModel(spec);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.removeModelDone(spec.displayName))));
  }

  /// Lets the user pick the interface language, or follow the device.
  Future<void> _pickLanguage() async {
    final selected = await showDialog<AppLanguage>(
      context: context,
      builder: (context) {
        final dialogL10n = AppLocalizations.of(context);
        return SimpleDialog(
          title: Text(dialogL10n.settingsLanguage),
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420, maxWidth: 320),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final language in AppLanguage.values)
                      _LanguageOption(
                        language: language,
                        label: language == AppLanguage.system
                            ? dialogL10n.languageSystem
                            : language.nativeName,
                        selected: _services.settings.appLanguage == language,
                        onTap: () => Navigator.pop(context, language),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
    if (selected != null && mounted) {
      _services.settings.appLanguage = selected;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return ContentColumn(
      maxWidth: 680,
      builder: (context, _) => ListenableBuilder(
        listenable: _changes,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
              child: Text(
                l10n.settingsTitle,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 18),
            _SectionHeader(
              title: l10n.settingsAppearance,
              subtitle: l10n.settingsAppearanceSubtitle,
            ),
            const SizedBox(height: 10),
            _AppearanceCard(settings: _services.settings),
            const SizedBox(height: 26),
            _SectionHeader(title: l10n.settingsLanguage, subtitle: l10n.settingsLanguageSubtitle),
            const SizedBox(height: 10),
            _LanguageCard(language: _services.settings.appLanguage, onTap: _pickLanguage),
            const SizedBox(height: 26),
            _SectionHeader(title: l10n.settingsLoadMode, subtitle: l10n.settingsLoadModeSubtitle),
            const SizedBox(height: 10),
            _LoadModeCard(
              model: _services.model,
              mode: _services.settings.loadMode,
              onChanged: _setLoadMode,
            ),
            const SizedBox(height: 26),
            _SectionHeader(title: l10n.settingsModels, subtitle: _storageSummary(l10n)),
            const SizedBox(height: 10),
            for (final spec in ModelCatalog.bySize) ...[
              _buildModelCard(context, spec, l10n),
              const SizedBox(height: 12),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 2, 6, 0),
              child: Text(
                l10n.settingsModelsNote,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _storageSummary(AppLocalizations l10n) {
    final model = _services.model;
    final installed = ModelCatalog.models.where(model.isInstalled).toList();
    if (installed.isEmpty) return l10n.settingsNoModels;
    final bytes = installed.fold<int>(0, (sum, spec) => sum + spec.sizeBytes);
    return l10n.settingsModelsInstalled(installed.length, formatBytes(bytes));
  }

  Widget _buildModelCard(BuildContext context, ModelSpec spec, AppLocalizations l10n) {
    final model = _services.model;
    final selected = model.model.id == spec.id;
    final installed = model.isInstalled(spec);
    final busy = model.isGenerating;
    return _ModelCard(
      spec: spec,
      selected: selected,
      installed: installed,
      canSwitch: !busy && !selected,
      canRemove: installed && !busy,
      onSelect: () => _select(spec),
      onDownload: () => _download(spec),
      onRetry: model.retry,
      onCancel: model.cancelDownload,
      onRedownload: model.redownload,
      onRemove: () => _confirmRemove(spec),
      state: selected ? _stateOf(model, l10n) : null,
    );
  }

  /// The live status of the selected model, or null for another model.
  _ModelState? _stateOf(ModelService model, AppLocalizations l10n) {
    switch (model.phase) {
      case ModelPhase.checking:
        return _ModelState(l10n.stateChecking);
      case ModelPhase.missing:
        return _ModelState(l10n.stateMissing, downloadable: true);
      case ModelPhase.downloading:
        return _ModelState(
          model.isVerifying ? l10n.stateVerifying : l10n.stateDownloading(_downloadDetail(model)),
          progress: model.downloadProgress,
          downloading: true,
        );
      case ModelPhase.loading:
        return _ModelState(l10n.stateLoading, progress: null, loading: true);
      case ModelPhase.available:
        return _ModelState(l10n.stateAvailable);
      case ModelPhase.ready:
        final String label;
        if (model.usesCpuFallback) {
          label = l10n.stateReadyCpu;
        } else {
          label = switch (model.loadMode) {
            LoadMode.cpu => l10n.stateReadyCpuOnly,
            LoadMode.gpu => l10n.stateReadyGpu,
            LoadMode.auto => l10n.stateReady,
          };
        }
        return _ModelState(label, ready: true);
      case ModelPhase.failed:
        final prefix = model.hasModel ? l10n.stateLoadFailed : l10n.stateDownloadFailed;
        return _ModelState(
          l10n.stateErrorDetail(prefix, model.errorMessage ?? l10n.stateUnknownError),
          failed: true,
          hasModel: model.hasModel,
        );
    }
  }

  String _downloadDetail(ModelService model) {
    final parts = <String>[];
    final progress = model.downloadProgress;
    if (progress != null) parts.add('${(progress * 100).toStringAsFixed(0)}%');
    final total = model.totalBytes;
    final received = formatBytes(model.receivedBytes);
    parts.add(total == null ? received : '$received / ${formatBytes(total)}');
    final speed = model.bytesPerSecond;
    if (speed != null && speed > 0) parts.add(formatSpeed(speed));
    return parts.join(' · ');
  }
}

/// The load mode's own name, for the recommendation line.
String _loadModeLabel(AppLocalizations l10n, LoadMode mode) => switch (mode) {
  LoadMode.auto => l10n.loadModeAuto,
  LoadMode.gpu => l10n.loadModeGpu,
  LoadMode.cpu => l10n.loadModeCpu,
};

/// What the hardware probe found, in one line.
String _deviceLine(AppLocalizations l10n, DeviceReport? report) {
  if (report == null) return l10n.loadDeviceChecking;
  final gpu = report.primaryGpu;
  if (gpu != null && gpu.memoryTotalBytes > 0) {
    return l10n.loadDeviceGpu(
      gpu.description,
      formatBytes(gpu.memoryFreeBytes),
      formatBytes(gpu.memoryTotalBytes),
    );
  }
  if (report.hasGpu) return l10n.loadDeviceGpuGeneric;
  return l10n.loadDeviceNone;
}

/// Why the recommendation picked its plan.
String _adviceText(AppLocalizations l10n, LoadAdvice advice) => switch (advice) {
  LoadAdvice.noGpu => l10n.loadAdviceNoGpu,
  LoadAdvice.gpuFits => l10n.loadAdviceGpuFits,
  LoadAdvice.partialFit => l10n.loadAdvicePartialFit,
  LoadAdvice.sharedMemory => l10n.loadAdviceSharedMemory,
  LoadAdvice.webGpu => l10n.loadAdviceGpuWeb,
  LoadAdvice.unknownGpu => l10n.loadAdviceUnknownGpu,
};

/// The catalog's one-line description in the interface language.
///
/// The spec's own summary is Chinese, so it is only the fallback for a model
/// added to the catalog without a translated description.
String _modelSummaryFor(AppLocalizations l10n, ModelSpec spec) {
  if (spec.id == ModelCatalog.qwen3_5_0_8b.id) return l10n.modelSummaryQwen08b;
  if (spec.id == ModelCatalog.minicpm5_1b.id) return l10n.modelSummaryMinicpm1b;
  if (spec.id == ModelCatalog.qwen3_5_2b.id) return l10n.modelSummaryQwen2b;
  if (spec.id == ModelCatalog.hyMt3Small.id) return l10n.modelSummaryHymt;
  if (spec.id == ModelCatalog.minicpm5_2b.id) return l10n.modelSummaryMinicpm2b;
  if (spec.id == ModelCatalog.gemma4E2b.id) return l10n.modelSummaryGemma;
  return spec.summary;
}

/// How the model is placed on the device, and what this device suggests.
class _LoadModeCard extends StatelessWidget {
  const _LoadModeCard({required this.model, required this.mode, required this.onChanged});

  final ModelService model;
  final LoadMode mode;
  final ValueChanged<LoadMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final report = model.deviceReport;
    final recommendation = report?.recommendationFor(modelBytes: model.model.sizeBytes);
    final options = [
      (LoadMode.auto, Icons.auto_awesome_rounded, l10n.loadModeAuto, l10n.loadModeAutoSubtitle),
      (LoadMode.gpu, Icons.bolt_rounded, l10n.loadModeGpu, l10n.loadModeGpuSubtitle),
      (LoadMode.cpu, Icons.memory_rounded, l10n.loadModeCpu, l10n.loadModeCpuSubtitle),
    ];
    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 13),
            child: Row(
              children: [
                Icon(Icons.developer_board_rounded, size: 21, color: scheme.onSurfaceVariant),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _deviceLine(l10n, report),
                    style: TextStyle(fontSize: 13, height: 1.4, color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
          const Divider(indent: 56, height: 1),
          for (final (index, option) in options.indexed) ...[
            if (index > 0) const Divider(indent: 56, height: 1),
            _LoadModeRow(
              icon: option.$2,
              title: option.$3,
              subtitle: option.$4,
              selected: mode == option.$1,
              onTap: () => onChanged(option.$1),
            ),
          ],
          if (recommendation != null) ...[
            const Divider(indent: 56, height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 10, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    recommendation.mode == mode
                        ? Icons.verified_rounded
                        : Icons.tips_and_updates_outlined,
                    size: 18,
                    color: recommendation.mode == mode ? scheme.primary : scheme.tertiary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 3,
                      children: [
                        Text(
                          l10n.loadAdviceTitle(_loadModeLabel(l10n, recommendation.mode)),
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          _adviceText(l10n, recommendation.advice),
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (recommendation.mode != mode) ...[
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => onChanged(recommendation.mode),
                      child: Text(l10n.actionUseRecommended),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One row of the load-mode card.
class _LoadModeRow extends StatelessWidget {
  const _LoadModeRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 13, 18, 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 21, color: scheme.onSurfaceVariant),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12.5, height: 1.4, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
              size: 20,
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// What the selected model is doing right now.
class _ModelState {
  const _ModelState(
    this.label, {
    this.progress,
    this.downloading = false,
    this.loading = false,
    this.ready = false,
    this.failed = false,
    this.hasModel = false,
    this.downloadable = false,
  });

  final String label;
  final double? progress;
  final bool downloading;
  final bool loading;
  final bool ready;
  final bool failed;

  /// Whether a downloaded file is behind a failed load.
  final bool hasModel;

  /// Whether the model has no usable file, so it has to be downloaded.
  final bool downloadable;
}

class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard({required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final options = [
      (
        ThemeMode.system,
        Icons.brightness_auto_rounded,
        l10n.themeFollowSystem,
        l10n.themeFollowSystemSubtitle,
      ),
      (ThemeMode.light, Icons.light_mode_rounded, l10n.themeLight, l10n.themeLightSubtitle),
      (ThemeMode.dark, Icons.dark_mode_rounded, l10n.themeDark, l10n.themeDarkSubtitle),
    ];
    return Card(
      child: Column(
        children: [
          for (final (index, option) in options.indexed) ...[
            if (index > 0) const Divider(indent: 56),
            InkWell(
              onTap: () => settings.themeMode = option.$1,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 13, 18, 13),
                child: Row(
                  children: [
                    Icon(option.$2, size: 21, color: scheme.onSurfaceVariant),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            option.$3,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            option.$4,
                            style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      settings.themeMode == option.$1
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 20,
                      color: settings.themeMode == option.$1
                          ? scheme.primary
                          : scheme.outlineVariant,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The chosen interface language, with a way to change it.
class _LanguageCard extends StatelessWidget {
  const _LanguageCard({required this.language, required this.onTap});

  final AppLanguage language;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final name = language == AppLanguage.system ? l10n.languageSystem : language.nativeName;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 15, 18, 15),
          child: Row(
            children: [
              Icon(Icons.language_rounded, size: 21, color: scheme.onSurfaceVariant),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
              Icon(Icons.unfold_more_rounded, size: 18, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// One row of the language dialog.
class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.language,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: selected ? Icon(Icons.check_rounded, size: 20, color: scheme.primary) : null,
              ),
              Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModelCard extends StatelessWidget {
  const _ModelCard({
    required this.spec,
    required this.selected,
    required this.installed,
    required this.canSwitch,
    required this.canRemove,
    required this.onSelect,
    required this.onDownload,
    required this.onRetry,
    required this.onCancel,
    required this.onRedownload,
    required this.onRemove,
    required this.state,
  });

  final ModelSpec spec;
  final bool selected;
  final bool installed;
  final bool canSwitch;
  final bool canRemove;
  final VoidCallback onSelect;
  final VoidCallback onDownload;
  final VoidCallback onRetry;
  final VoidCallback onCancel;
  final VoidCallback onRedownload;
  final VoidCallback onRemove;

  /// The live status, only for the selected model.
  final _ModelState? state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final status = state;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: selected ? scheme.primaryContainer : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.memory_rounded,
                    size: 23,
                    color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 5,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            spec.displayName,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                          _Tag('${spec.parameterSize} · ${spec.quantization}'),
                          _Tag(l10n.modelApproxSize(formatBytes(spec.sizeBytes))),
                          if (selected) _Tag(l10n.modelInUse, accent: true),
                        ],
                      ),
                      Text(
                        _modelSummaryFor(l10n, spec),
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (!selected)
                  TextButton(
                    onPressed: canSwitch ? onSelect : null,
                    child: Text(l10n.actionSwitch),
                  ),
                if (installed)
                  IconButton(
                    tooltip: l10n.removeModelTooltip,
                    onPressed: canRemove ? onRemove : null,
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    color: scheme.onSurfaceVariant,
                  ),
              ],
            ),
            if (status != null) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 10),
              _StatusLine(
                status: status,
                onDownload: onDownload,
                onRetry: onRetry,
                onCancel: onCancel,
                onRedownload: onRedownload,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The selected model's status, with the action its state calls for.
class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.status,
    required this.onDownload,
    required this.onRetry,
    required this.onCancel,
    required this.onRedownload,
  });

  final _ModelState status;
  final VoidCallback onDownload;
  final VoidCallback onRetry;
  final VoidCallback onCancel;
  final VoidCallback onRedownload;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final failed = status.failed;
    final accent = failed ? scheme.error : scheme.primary;

    final IconData icon;
    if (status.ready) {
      icon = Icons.check_circle_outline_rounded;
    } else if (failed) {
      icon = Icons.error_outline_rounded;
    } else if (status.downloading || status.loading) {
      icon = Icons.downloading_rounded;
    } else {
      icon = Icons.info_outline_rounded;
    }

    final actions = <Widget>[];
    if (status.failed) {
      actions.add(FilledButton(onPressed: onRetry, child: Text(l10n.actionRetry)));
      if (status.hasModel) {
        actions.add(TextButton(onPressed: onRedownload, child: Text(l10n.actionRedownload)));
      }
    } else if (status.downloading) {
      actions.add(TextButton(onPressed: onCancel, child: Text(l10n.actionCancel)));
    } else if (status.downloadable) {
      actions.add(
        FilledButton.icon(
          onPressed: onDownload,
          icon: const Icon(Icons.download_rounded, size: 18),
          label: Text(l10n.actionDownload),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                status.label,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: failed ? scheme.error : scheme.onSurfaceVariant,
                ),
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(width: 8),
              Wrap(spacing: 8, children: actions),
            ],
          ],
        ),
        if (status.downloading)
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: status.progress, minHeight: 6),
          ),
        if (status.loading)
          const ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            child: LinearProgressIndicator(minHeight: 6),
          ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {this.accent = false});

  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: accent ? scheme.primary.withValues(alpha: 0.12) : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: accent ? scheme.primary : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12.5, color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
