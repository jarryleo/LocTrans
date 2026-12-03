import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/model_service.dart';

/// Tells the user what the model is doing whenever that needs their attention:
/// a download to start, cancel or retry, or a load to wait for.
///
/// It takes no space once the model is downloaded and out of the way.
///
/// Choosing and downloading models happens on the settings page, so the
/// download prompt sends the user there with [onManage].
class ModelBanner extends StatelessWidget {
  const ModelBanner({super.key, required this.model, required this.onManage});

  final ModelService model;

  /// Opens the settings page, where the model is picked and downloaded.
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) => AnimatedSize(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: model.phase.needsAttention
              ? _Banner(model, onManage)
              : const SizedBox(width: double.infinity),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner(this.model, this.onManage);

  final ModelService model;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final phase = model.phase;
    final failed = phase == ModelPhase.failed;
    final accent = failed ? scheme.error : scheme.primary;

    final Widget badge;
    final String title;
    final String? subtitle;
    final Widget? progress;
    final List<Widget> trailing;
    switch (phase) {
      case ModelPhase.checking:
        badge = const _Ring();
        title = '正在检查本地模型…';
        subtitle = null;
        progress = null;
        trailing = const [];
      case ModelPhase.missing:
        badge = _BadgeIcon(Icons.cloud_download_outlined, accent);
        title = '还没有可用的模型';
        subtitle =
            '${model.displayName} · 约 ${formatBytes(model.model.sizeBytes)}，到设置页选择并下载';
        progress = null;
        trailing = [
          FilledButton.icon(
            onPressed: onManage,
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: const Text('去设置'),
          ),
        ];
      case ModelPhase.downloading:
        badge = _Ring(value: model.downloadProgress);
        title = model.isVerifying ? '正在校验模型…' : '正在下载模型';
        subtitle = _downloadDetail();
        progress = ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: model.downloadProgress, minHeight: 6),
        );
        trailing = [
          TextButton(onPressed: model.cancelDownload, child: const Text('取消')),
        ];
      case ModelPhase.loading:
        badge = const _Ring();
        title = '正在加载模型到内存…';
        subtitle = null;
        progress = const ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          child: LinearProgressIndicator(minHeight: 6),
        );
        trailing = const [];
      case ModelPhase.failed:
        badge = _BadgeIcon(Icons.error_outline_rounded, accent);
        title = model.hasModel ? '模型加载失败' : '模型下载失败';
        subtitle = model.errorMessage;
        progress = null;
        trailing = [
          FilledButton(onPressed: model.retry, child: const Text('重试')),
          if (model.hasModel)
            TextButton(onPressed: model.redownload, child: const Text('重新下载')),
        ];
      case ModelPhase.available:
      case ModelPhase.ready:
        return const SizedBox(width: double.infinity);
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        color: (failed ? scheme.errorContainer : scheme.primaryContainer).withValues(
          alpha: dark ? 0.3 : 0.5,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Row(
            children: [
              badge,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 12.5, height: 1.4, color: scheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              // The failure text is long, so its buttons go underneath it.
              if (!failed) ...trailing,
            ],
          ),
          if (progress != null) progress,
          if (failed)
            Wrap(
              spacing: 8,
              children: trailing,
            ),
        ],
      ),
    );
  }

  String? _downloadDetail() {
    if (model.isVerifying) return null;
    final total = model.totalBytes;
    final received = formatBytes(model.receivedBytes);
    final parts = [total == null ? received : '$received / ${formatBytes(total)}'];
    final speed = model.bytesPerSecond;
    if (speed != null && speed > 0) {
      parts.add(formatSpeed(speed));
      final remaining = model.remaining;
      if (remaining != null && !remaining.isNegative) {
        parts.add('剩余 ${formatRemaining(remaining)}');
      }
    }
    return parts.join(' · ');
  }
}

class _Ring extends StatelessWidget {
  const _Ring({this.value});

  final double? value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Padding(
        padding: const EdgeInsets.all(7),
        child: CircularProgressIndicator(value: value, strokeWidth: 2.8),
      ),
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  const _BadgeIcon(this.icon, this.color);

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), shape: BoxShape.circle),
      child: Icon(icon, size: 22, color: color),
    );
  }
}
