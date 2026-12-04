import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/model_service.dart';
import '../l10n/app_localizations.dart';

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
    final l10n = AppLocalizations.of(context);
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
        title = l10n.bannerChecking;
        subtitle = null;
        progress = null;
        trailing = const [];
      case ModelPhase.missing:
        badge = _BadgeIcon(Icons.cloud_download_outlined, accent);
        title = l10n.bannerNoModel;
        subtitle = l10n.bannerNoModelDetail(
          model.displayName,
          formatBytes(model.model.sizeBytes),
        );
        progress = null;
        trailing = [
          FilledButton.icon(
            onPressed: onManage,
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: Text(l10n.actionOpenSettings),
          ),
        ];
      case ModelPhase.downloading:
        badge = _Ring(value: model.downloadProgress);
        title = model.isVerifying ? l10n.bannerVerifying : l10n.bannerDownloading;
        subtitle = _downloadDetail(l10n);
        progress = ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: model.downloadProgress, minHeight: 6),
        );
        trailing = [
          TextButton(onPressed: model.cancelDownload, child: Text(l10n.actionCancel)),
        ];
      case ModelPhase.loading:
        badge = const _Ring();
        title = l10n.bannerLoading;
        subtitle = null;
        progress = const ClipRRect(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          child: LinearProgressIndicator(minHeight: 6),
        );
        trailing = const [];
      case ModelPhase.failed:
        badge = _BadgeIcon(Icons.error_outline_rounded, accent);
        title = model.hasModel ? l10n.bannerLoadFailed : l10n.bannerDownloadFailed;
        subtitle = model.errorMessage;
        progress = null;
        trailing = [
          FilledButton(onPressed: model.retry, child: Text(l10n.actionRetry)),
          if (model.hasModel)
            TextButton(onPressed: model.redownload, child: Text(l10n.actionRedownload)),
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

  String? _downloadDetail(AppLocalizations l10n) {
    if (model.isVerifying) return null;
    final total = model.totalBytes;
    final received = formatBytes(model.receivedBytes);
    final parts = [total == null ? received : '$received / ${formatBytes(total)}'];
    final speed = model.bytesPerSecond;
    if (speed != null && speed > 0) {
      parts.add(formatSpeed(speed));
      final remaining = model.remaining;
      if (remaining != null && !remaining.isNegative) {
        parts.add(l10n.downloadRemaining(_remainingText(l10n, remaining)));
      }
    }
    return parts.join(' · ');
  }

  /// Says how long is left in the interface language, without seconds when
  /// they are zero.
  static String _remainingText(AppLocalizations l10n, Duration remaining) {
    final seconds = remaining.inSeconds;
    if (seconds < 60) return l10n.durationSeconds(seconds);
    final minutes = seconds ~/ 60;
    final rest = seconds % 60;
    return rest == 0
        ? l10n.durationMinutes(minutes)
        : l10n.durationMinutesSeconds(minutes, rest);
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
