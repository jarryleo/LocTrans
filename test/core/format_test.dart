import 'package:flutter_test/flutter_test.dart';
import 'package:loctrans/core/format.dart';
import 'package:loctrans/core/model_spec.dart';

void main() {
  group('formatBytes', () {
    test('formats sizes the way download dialogs do', () {
      expect(formatBytes(0), '0 B');
      expect(formatBytes(1023), '1023 B');
      expect(formatBytes(1536), '1.5 KB');
      expect(formatBytes(ModelCatalog.qwen3_5_0_8b.sizeBytes), '507.8 MB');
      expect(formatBytes(5 * 1024 * 1024 * 1024), '5.0 GB');
    });
  });

  group('formatSpeed', () {
    test('formats bytes per second', () {
      expect(formatSpeed(0), '0 B/s');
      expect(formatSpeed(6.2 * 1024 * 1024), '6.2 MB/s');
    });
  });

  group('formatRemaining', () {
    test('formats a remaining time', () {
      expect(formatRemaining(const Duration(seconds: 45)), '45秒');
      expect(formatRemaining(const Duration(seconds: 80)), '1分20秒');
      expect(formatRemaining(const Duration(minutes: 2)), '2分');
    });
  });

  group('SpeedMeter', () {
    var elapsed = Duration.zero;
    late SpeedMeter meter;

    setUp(() {
      elapsed = Duration.zero;
      meter = SpeedMeter(elapsed: () => elapsed);
    });

    test('has no speed from a single sample', () {
      expect(meter.sample(100), isNull);
    });

    test('measures bytes per second between samples', () {
      meter.sample(100);
      elapsed = const Duration(seconds: 2);
      expect(meter.sample(400), 150);
    });

    test('averages over the window', () {
      meter.sample(0);
      elapsed = const Duration(milliseconds: 100);
      meter.sample(1000); // 10 KB/s
      elapsed = const Duration(milliseconds: 900);
      // The first sample is now outside the 800 ms window, so the speed is
      // measured against the 1000-byte sample instead of the origin.
      expect(meter.sample(1900), closeTo(1125, 0.001));
    });

    test('starts over when a download resumes from fewer bytes', () {
      meter.sample(100);
      elapsed = const Duration(seconds: 1);
      expect(meter.sample(200), 100);
      expect(meter.sample(50), isNull);
    });
  });
}
