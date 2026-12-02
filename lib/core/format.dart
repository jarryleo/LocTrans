import 'dart:collection';

/// Formats [bytes] the way download dialogs do, as "507.9 MB".
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = ['KB', 'MB', 'GB'];
  var value = bytes / 1024;
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  return '${value.toStringAsFixed(1)} ${units[unit]}';
}

/// Formats a speed in bytes per second, as "6.2 MB/s".
String formatSpeed(double bytesPerSecond) => '${formatBytes(bytesPerSecond.round())}/s';

/// Formats a remaining time as "40秒" or "1分20秒".
String formatRemaining(Duration remaining) {
  final seconds = remaining.inSeconds;
  if (seconds < 60) return '$seconds秒';
  final minutes = seconds ~/ 60;
  final rest = seconds % 60;
  return rest == 0 ? '$minutes分' : '$minutes分$rest秒';
}

/// Estimates a download speed from byte counts, averaged over the last
/// [window] so a single burst does not make the number jump.
class SpeedMeter {
  SpeedMeter({this.window = const Duration(milliseconds: 800), Duration Function()? elapsed})
    : _elapsed = elapsed ?? _stopwatch();

  final Duration window;
  final Duration Function() _elapsed;
  final Queue<(Duration, int)> _samples = Queue();

  /// Records that [receivedBytes] have arrived so far.
  ///
  /// Returns the speed in bytes per second, or null until two samples are far
  /// enough apart to measure.
  double? sample(int receivedBytes) {
    // A resumed download can report fewer bytes than before; start over.
    if (_samples.isNotEmpty && receivedBytes < _samples.last.$2) _samples.clear();
    final now = _elapsed();
    _samples.add((now, receivedBytes));
    final horizon = now - window;
    while (_samples.length > 2 && _samples.first.$1 <= horizon) {
      _samples.removeFirst();
    }
    final first = _samples.first;
    final last = _samples.last;
    final seconds = (last.$1 - first.$1).inMicroseconds / Duration.microsecondsPerSecond;
    if (seconds <= 0) return null;
    return (last.$2 - first.$2) / seconds;
  }
}

Duration Function() _stopwatch() {
  final watch = Stopwatch()..start();
  return () => watch.elapsed;
}
