import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart';

/// Where the selected model runs in memory.
///
/// The choice maps onto [ModelParams]: [auto] lets the runtime pick a device
/// and fits the GPU offload to the free video memory, [gpu] demands the
/// graphics card, and [cpu] keeps every layer on the processor.
enum LoadMode {
  /// Fit the load to the free graphics memory, on whatever device the
  /// runtime finds best. A card that cannot hold the model is not an error:
  /// the model ends up on the CPU.
  auto,

  /// Ask for the graphics card. The free memory still decides how many
  /// layers go there; a card that cannot take any layer fails the load, and
  /// the service retries on the CPU.
  gpu,

  /// Keep every layer on the processor, which needs no graphics support at
  /// all.
  cpu;

  /// Reads the stored key, falling back to [auto] for an unknown one.
  static LoadMode fromName(String? name) =>
      values.firstWhere((mode) => mode.name == name, orElse: () => auto);
}

/// Why a [LoadMode] is the right plan for a device.
enum LoadAdvice {
  /// No usable graphics card, so only the CPU can be relied on.
  noGpu,

  /// The card's free memory holds the whole model.
  gpuFits,

  /// A card exists, but not enough free memory for the whole model.
  partialFit,

  /// The processor and graphics share memory, so offloading costs none.
  sharedMemory,

  /// The browser exposes WebGPU.
  webGpu,

  /// A card exists but reports no usable memory figure.
  unknownGpu,
}

/// What the engine could find out about this device's compute hardware.
///
/// [devices] and [gpuSupported] answer different questions: a device list
/// names the cards and their memory, while the flag says whether the runtime
/// has any GPU path at all, which is the only answer on the web and on some
/// platforms that do not enumerate devices.
class DeviceReport {
  const DeviceReport({
    this.devices = const [],
    this.gpuSupported = false,
    this.vram = (total: 0, free: 0),
  });

  /// The GPU-class devices the engine enumerated, CPU devices excluded.
  final List<GpuDeviceInfo> devices;

  /// Whether the runtime can run the model on a GPU at all.
  final bool gpuSupported;

  /// Total and free video memory the backend reports, which may be `(0, 0)`
  /// when it cannot tell.
  final ({int total, int free}) vram;

  /// Whether any GPU path exists on this device.
  bool get hasGpu => gpuSupported || devices.isNotEmpty;

  /// The card the model would use: a dedicated card with the most free
  /// memory, otherwise the integrated card with the most.
  GpuDeviceInfo? get primaryGpu {
    GpuDeviceInfo? best;
    for (final device in devices) {
      if (device.type == GpuDeviceType.cpu) continue;
      if (best == null) {
        best = device;
        continue;
      }
      final better = best;
      if (device.isDiscreteGpu != better.isDiscreteGpu) {
        if (device.isDiscreteGpu) best = device;
      } else if (device.memoryFreeBytes > better.memoryFreeBytes) {
        best = device;
      }
    }
    return best;
  }

  /// The plan this hardware suggests for a model of [modelBytes], and why.
  ///
  /// The whole model counts against the card with the fitting margin left
  /// free, since that is what keeps a Vulkan or CUDA load from failing to
  /// allocate. Platforms that share memory between processor and graphics
  /// skip the fit, so they are judged separately.
  ({LoadMode mode, LoadAdvice advice}) recommendationFor({required int modelBytes}) {
    if (kIsWeb) {
      return gpuSupported
          ? (mode: LoadMode.gpu, advice: LoadAdvice.webGpu)
          : (mode: LoadMode.cpu, advice: LoadAdvice.noGpu);
    }
    if (!hasGpu) return (mode: LoadMode.cpu, advice: LoadAdvice.noGpu);

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        // Vulkan (Android) and Metal (iOS) share memory with the processor,
        // and llama.cpp skips the fit there, so offloading is free.
        return (mode: LoadMode.gpu, advice: LoadAdvice.sharedMemory);
      case TargetPlatform.macOS:
        // Metal is fine on Apple silicon but can garble output on Intel
        // Macs, which only the runtime can tell apart. Let it choose.
        return (mode: LoadMode.auto, advice: LoadAdvice.sharedMemory);
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        break;
    }

    final gpu = primaryGpu;
    final free = gpu == null ? vram.free : gpu.memoryFreeBytes;
    if (free <= 0) return (mode: LoadMode.auto, advice: LoadAdvice.unknownGpu);
    final needed = modelBytes + GpuMemoryFit.defaultMarginBytes;
    if (free >= needed) return (mode: LoadMode.gpu, advice: LoadAdvice.gpuFits);
    return (mode: LoadMode.auto, advice: LoadAdvice.partialFit);
  }
}
