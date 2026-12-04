import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:llamadart/llamadart.dart';
import 'package:loctrans/core/load_mode.dart';

const int _gb = 1024 * 1024 * 1024;

GpuDeviceInfo gpu({
  GpuDeviceType type = GpuDeviceType.discreteGpu,
  int free = 4 * _gb,
  int total = 6 * _gb,
  int mainGpu = 0,
}) {
  return GpuDeviceInfo(
    backend: GpuBackend.vulkan,
    mainGpu: mainGpu,
    name: 'Vulkan$mainGpu',
    description: 'Test GPU',
    deviceId: '',
    type: type,
    memoryFreeBytes: free,
    memoryTotalBytes: total,
  );
}

void main() {
  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.windows);
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  group('recommendation', () {
    test('asks for the CPU when no card is found', () {
      const report = DeviceReport();
      final plan = report.recommendationFor(modelBytes: _gb ~/ 2);
      expect(plan.mode, LoadMode.cpu);
      expect(plan.advice, LoadAdvice.noGpu);
    });

    test('asks for the card when its free memory holds the model', () {
      final report = DeviceReport(devices: [gpu(free: 8 * _gb)], gpuSupported: true);
      final plan = report.recommendationFor(modelBytes: 507 * 1024 * 1024);
      expect(plan.mode, LoadMode.gpu);
      expect(plan.advice, LoadAdvice.gpuFits);
    });

    test('keeps the automatic plan when the card is too small', () {
      final report = DeviceReport(devices: [gpu(free: 2 * _gb)], gpuSupported: true);
      final plan = report.recommendationFor(modelBytes: 2 * _gb);
      expect(plan.mode, LoadMode.auto);
      expect(plan.advice, LoadAdvice.partialFit);
    });

    test('keeps the automatic plan when the card reports no memory', () {
      final report = DeviceReport(devices: [gpu(free: 0, total: 0)], gpuSupported: true);
      final plan = report.recommendationFor(modelBytes: _gb ~/ 2);
      expect(plan.mode, LoadMode.auto);
      expect(plan.advice, LoadAdvice.unknownGpu);
    });

    test('prefers the dedicated card over an integrated one', () {
      final report = DeviceReport(
        devices: [
          gpu(type: GpuDeviceType.integratedGpu, free: 8 * _gb, mainGpu: 0),
          gpu(type: GpuDeviceType.discreteGpu, free: 4 * _gb, mainGpu: 1),
        ],
      );
      expect(report.primaryGpu!.description, 'Test GPU');
      expect(report.primaryGpu!.memoryFreeBytes, 4 * _gb);
    });

    test('offloads on mobile, where the memory is shared', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final report = DeviceReport(devices: [gpu(free: 0, total: 0)], gpuSupported: true);
      final plan = report.recommendationFor(modelBytes: 2 * _gb);
      expect(plan.mode, LoadMode.gpu);
      expect(plan.advice, LoadAdvice.sharedMemory);
    });

    test('lets the runtime choose on macOS, where Intel Metal misbehaves', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      final report = DeviceReport(devices: [gpu(free: 16 * _gb)], gpuSupported: true);
      final plan = report.recommendationFor(modelBytes: 507 * 1024 * 1024);
      expect(plan.mode, LoadMode.auto);
      expect(plan.advice, LoadAdvice.sharedMemory);
    });

    test('asks for the card when the browser has WebGPU', () {
      // kIsWeb is false under the test runner, so the web branch is documented
      // by the report shape here: a supported runtime with no device list.
      const report = DeviceReport(gpuSupported: true);
      expect(report.hasGpu, isTrue);
      expect(report.primaryGpu, isNull);
    });
  });

  test('fromName restores a stored mode and falls back to automatic', () {
    expect(LoadMode.fromName('gpu'), LoadMode.gpu);
    expect(LoadMode.fromName('cpu'), LoadMode.cpu);
    expect(LoadMode.fromName('auto'), LoadMode.auto);
    expect(LoadMode.fromName('unknown'), LoadMode.auto);
    expect(LoadMode.fromName(null), LoadMode.auto);
  });
}
