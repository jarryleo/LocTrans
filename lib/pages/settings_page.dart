import 'dart:async';

import 'package:flutter/material.dart';

import '../app_services.dart';
import '../core/format.dart';
import '../core/model_service.dart';
import '../core/model_spec.dart';
import '../core/page_navigation.dart';
import '../core/settings_controller.dart';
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
  }

  @override
  void dispose() {
    _services.pages.removeListener(_onPageChanged);
    super.dispose();
  }

  /// A model deleted outside the app is noticed when the page is opened again.
  void _onPageChanged() {
    if (_services.pages.page == PageNavigation.settings) {
      unawaited(_services.model.refreshInstalled());
    }
  }

  Future<void> _select(ModelSpec spec) async {
    final switched = await _services.selectModel(spec);
    if (switched || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('正在生成回复，请稍后再切换模型')),
    );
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除模型文件？'),
        content: Text(
          '将删除 ${spec.displayName} 的模型文件（${formatBytes(spec.sizeBytes)}），'
          '之后需要时再下载。',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('删除')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _services.model.removeModel(spec);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已删除 ${spec.displayName} 的模型文件')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                '设置',
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 18),
            const _SectionHeader(title: '外观', subtitle: '选择界面配色，切换后立即生效'),
            const SizedBox(height: 10),
            _AppearanceCard(settings: _services.settings),
            const SizedBox(height: 26),
            _SectionHeader(title: '本地模型', subtitle: _storageSummary()),
            const SizedBox(height: 10),
            for (final spec in ModelCatalog.bySize) ...[
              _buildModelCard(context, spec),
              const SizedBox(height: 12),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 2, 6, 0),
              child: Text(
                '切换模型会先释放当前模型占用的内存，之后在下次翻译或对话时加载。'
                '模型文件保存在本机，下载完成后即可离线使用。',
                style: TextStyle(fontSize: 12.5, height: 1.5, color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _storageSummary() {
    final model = _services.model;
    final installed = ModelCatalog.models.where(model.isInstalled).toList();
    if (installed.isEmpty) return '还没有下载任何模型，先选一个再下载';
    final bytes = installed.fold<int>(0, (sum, spec) => sum + spec.sizeBytes);
    return '已下载 ${installed.length} 个，占用约 ${formatBytes(bytes)}';
  }

  Widget _buildModelCard(BuildContext context, ModelSpec spec) {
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
      state: selected ? _stateOf(model) : null,
    );
  }

  /// The live status of the selected model, or null for another model.
  _ModelState? _stateOf(ModelService model) {
    switch (model.phase) {
      case ModelPhase.checking:
        return const _ModelState('正在检查本地文件…');
      case ModelPhase.missing:
        return const _ModelState('尚未下载', downloadable: true);
      case ModelPhase.downloading:
        return _ModelState(
          model.isVerifying ? '正在校验文件完整性…' : '正在下载 · ${_downloadDetail(model)}',
          progress: model.downloadProgress,
          downloading: true,
        );
      case ModelPhase.loading:
        return const _ModelState('正在加载到内存…', progress: null, loading: true);
      case ModelPhase.available:
        return const _ModelState('已下载，首次使用时加载到内存');
      case ModelPhase.ready:
        return _ModelState(
          model.usesCpuFallback ? '已加载到内存 · 显卡显存不足，改用 CPU 运行' : '已加载到内存',
          ready: true,
        );
      case ModelPhase.failed:
        final prefix = model.hasModel ? '模型加载失败' : '模型下载失败';
        return _ModelState(
          '$prefix：${model.errorMessage ?? '未知错误'}',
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

  static const _options = [
    (ThemeMode.system, Icons.brightness_auto_rounded, '跟随系统', '跟随系统的浅色或深色设置'),
    (ThemeMode.light, Icons.light_mode_rounded, '浅色', '始终使用浅色界面'),
    (ThemeMode.dark, Icons.dark_mode_rounded, '深色', '始终使用深色界面'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Column(
        children: [
          for (final (index, option) in _options.indexed) ...[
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
                      color: settings.themeMode == option.$1 ? scheme.primary : scheme.outlineVariant,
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
                          _Tag('约 ${formatBytes(spec.sizeBytes)}'),
                          if (selected) _Tag('使用中', accent: true),
                        ],
                      ),
                      Text(
                        spec.summary,
                        style: TextStyle(fontSize: 12.5, height: 1.45, color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (!selected)
                  TextButton(
                    onPressed: canSwitch ? onSelect : null,
                    child: const Text('切换'),
                  ),
                if (installed)
                  IconButton(
                    tooltip: '删除已下载的模型文件',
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
      actions.add(FilledButton(onPressed: onRetry, child: const Text('重试')));
      if (status.hasModel) {
        actions.add(TextButton(onPressed: onRedownload, child: const Text('重新下载')));
      }
    } else if (status.downloading) {
      actions.add(TextButton(onPressed: onCancel, child: const Text('取消')));
    } else if (status.downloadable) {
      actions.add(
        FilledButton.icon(
          onPressed: onDownload,
          icon: const Icon(Icons.download_rounded, size: 18),
          label: const Text('下载'),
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
                style: TextStyle(fontSize: 12.5, height: 1.45, color: failed ? scheme.error : scheme.onSurfaceVariant),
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
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12.5, color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
