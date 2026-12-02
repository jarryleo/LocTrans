# LocTrans

**在本地跑大模型的翻译小工具 —— 译文不离开设备，模型下载完成后全程离线。**
*A small translation app that runs an LLM on your device — translations never leave the machine, and it works fully offline once the model is downloaded.*

[English](#english) · [中文](#中文)

![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white)
![Platform](https://img.shields.io/badge/Windows%2010%2B%20%7C%20Android%207.0%2B-4C6BF5)
![Model](https://img.shields.io/badge/Model-Qwen3.5--0.8B%20Q4__K__M-6B5B95)
![Version](https://img.shields.io/badge/Version-1.0.0-2EA043)

Built with Flutter and [llamadart](https://pub.dev/packages/llamadart) (llama.cpp), running a GGUF model directly on the device. Ships for Windows and Android; the same code builds for macOS / iOS / Linux / Web.

---

## English

### Download

| Platform | File | Notes |
| --- | --- | --- |
| Windows x64 | [LocTrans-Setup-1.0.0-x64.zip](https://github.com/jarryleo/LocTrans/releases/download/1.0.0/LocTrans-Setup-1.0.0-x64.zip) | Unzip and run the installer; Windows 10 or later |
| Android | [LocTrans-1.0.0-release.zip](https://github.com/jarryleo/LocTrans/releases/download/1.0.0/LocTrans-1.0.0-release.zip) | Unzip and install the APK; Android 7.0 (minSdk 24) or later |

More builds on the [Releases](https://github.com/jarryleo/LocTrans/releases) page.

> **The installers do not bundle the model.** On first use the app downloads Qwen3.5-0.8B (about 508 MB), then loads it into memory. No network is needed after that.

### Features

- **Translate page** — source text on top, streamed translation below; copy, paste, clear, and `Ctrl / Cmd + Enter` to translate.
- **Automatic direction** — with Chinese selected as the target, Chinese input is translated into English; every other selection is honoured as-is.
- **14 target languages** — Chinese, English, Japanese, Korean, French, German, Spanish, Portuguese, Italian, Russian, Arabic, Thai, Vietnamese, Indonesian.
- **Chat page** — free-form conversation with the local model, streamed, copyable, with a "New chat" action.
- **Lazy model lifecycle** — nothing is loaded at startup; the first request loads the model. Downloads show progress, speed and ETA, are verified against SHA-256, and can be released from memory when idle.
- **Material 3 UI** — light / dark / system theme, bottom navigation on narrow windows, a rail on wide ones.

### Model

| Item | Value |
| --- | --- |
| Model | Qwen3.5-0.8B (GGUF, Q4_K_M) |
| File size | 532,517,120 bytes (~508 MB) |
| URL | `https://modelscope.cn/models/unsloth/Qwen3.5-0.8B-GGUF/resolve/master/Qwen3.5-0.8B-Q4_K_M.gguf` |
| SHA-256 | `bd258782e35f7f458f8aced1adc053e6e92e89bc735ba3be89d38a06121dc517` |

These values live in `lib/core/model_spec.dart`; change URL, size and checksum together if you swap the model.

### Build from source

Requires Flutter 3.50.1 / Dart 3.14 (the Dart SDK floor is `^3.10.7`, imposed by llamadart). Android also needs Java 17, Gradle 9.5.0 + AGP 9.3.1, and `compileSdk` / `targetSdk` 36.

```bash
flutter pub get
flutter analyze

# Desktop
flutter run -d windows

# Windows release
flutter build windows --release
# Then build the installer with Inno Setup 6 -> dist\LocTrans-Setup-1.0.0-x64.exe
& "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" tool\windows_installer.iss

# Android release
flutter build apk --release
```

- `hooks.user_defines` in `pubspec.yaml` keeps only the `llama_cpp` runtime; this project runs GGUF models only.
- Gradle and AGP versions on Android must be changed as a pair (Gradle 9.5.0 ↔ AGP 9.3.1, or Gradle 9.3.1 ↔ AGP 9.1.x).
- `kotlin.incremental=false` in `android/gradle.properties` works around a cross-drive incremental cache error (checkout on `D:`, pub cache on `C:`); drop it once both live on the same drive.
- The web build has no local model file — the browser downloads it while loading, which relies on modelscope.cn returning `Access-Control-Allow-Origin: *`.

### Project layout

```
lib/
├── main.dart              # entry point
├── app_services.dart      # dependency wiring: settings, model, controllers
├── app.dart               # app shell: navigation, theme switching
├── core/                  # business logic (plain Dart, no widgets)
│   ├── model_service.dart # download / load / generate state machine
│   ├── translator.dart    # script detection, target resolution, prompts, cleanup
│   ├── chat_controller.dart, translate_controller.dart
│   ├── languages.dart, model_spec.dart, settings_controller.dart
├── pages/                 # translate page, chat page
├── widgets/               # language menu, model banner, shared widgets
└── theme.dart             # Material 3 light and dark themes
```

Development conventions and known issues: [AGENTS.md](AGENTS.md). Product spec (Chinese): [DEV.md](DEV.md).

### Notes and limitations

- The first run must download the model; afterwards the app is fully offline unless you trigger another download.
- Translations are prompted to output the translation only, capped at 1536 tokens per request — very long input can be truncated, and the UI says so.
- A 0.8B model trades accuracy for size and speed; long sentences and low-resource languages are weaker than larger models. It is meant for everyday short text.
- Translation and chat share one model instance, so only one generation runs at a time.

### Credits

On-device inference by [llamadart](https://pub.dev/packages/llamadart) and [llama.cpp](https://github.com/ggml-org/llama.cpp). Model by [Qwen](https://github.com/QwenLM), published as [unsloth/Qwen3.5-0.8B-GGUF](https://modelscope.cn/models/unsloth/Qwen3.5-0.8B-GGUF) on [ModelScope](https://modelscope.cn).

---

## 中文

### 下载

| 平台 | 文件 | 说明 |
| --- | --- | --- |
| Windows x64 | [LocTrans-Setup-1.0.0-x64.zip](https://github.com/jarryleo/LocTrans/releases/download/1.0.0/LocTrans-Setup-1.0.0-x64.zip) | 解压后运行安装程序，需 Windows 10 及以上 |
| Android | [LocTrans-1.0.0-release.zip](https://github.com/jarryleo/LocTrans/releases/download/1.0.0/LocTrans-1.0.0-release.zip) | 解压后安装 APK，需 Android 7.0（minSdk 24）及以上 |

更多版本见 [Releases](https://github.com/jarryleo/LocTrans/releases)。

> **安装包不含模型文件。** 首次使用需在应用内下载 Qwen3.5-0.8B（约 508 MB），之后才会加载到内存；此后除主动重新下载外完全离线。

### 功能

- **翻译页**：上方输入原文，下方流式输出译文，支持复制、粘贴、清空，`Ctrl / Cmd + Enter` 直接翻译。
- **自动判断方向**：目标语言选为中文时，输入中文自动翻成英文；其余情况严格按所选目标语言翻译。
- **14 种目标语言**：中文、英语、日语、韩语、法语、德语、西班牙语、葡萄牙语、意大利语、俄语、阿拉伯语、泰语、越南语、印尼语。
- **对话页**：和本地模型自由聊天，流式输出、可复制、可随时「新对话」。
- **模型懒加载**：启动时不占内存，第一次翻译或对话才加载；下载时显示进度、速度与剩余时间，完成后校验 SHA-256，闲置时可手动「释放内存」。
- **Material 3 UI**：浅色 / 深色 / 跟随系统，窄屏底部导航、宽屏侧边导航。

### 模型

| 项 | 值 |
| --- | --- |
| 模型 | Qwen3.5-0.8B（GGUF, Q4_K_M） |
| 文件大小 | 532,517,120 字节（约 508 MB） |
| 下载地址 | `https://modelscope.cn/models/unsloth/Qwen3.5-0.8B-GGUF/resolve/master/Qwen3.5-0.8B-Q4_K_M.gguf` |
| SHA-256 | `bd258782e35f7f458f8aced1adc053e6e92e89bc735ba3be89d38a06121dc517` |

模型信息与校验值硬编码在 `lib/core/model_spec.dart`，更换模型时需同时更新下载地址、大小和校验值。

### 从源码构建

要求：Flutter 3.50.1 / Dart 3.14（Dart SDK 下限为 `^3.10.7`，由 llamadart 决定）；Android 另需 Java 17，Gradle 9.5.0 + AGP 9.3.1，`compileSdk` / `targetSdk` 36。

```bash
flutter pub get
flutter analyze

# 桌面运行
flutter run -d windows

# Windows 发布包
flutter build windows --release
# 再用 Inno Setup 6 打安装包，产物为 dist\LocTrans-Setup-1.0.0-x64.exe
& "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" tool\windows_installer.iss

# Android 发布包
flutter build apk --release
```

- `pubspec.yaml` 的 `hooks.user_defines` 只保留 `llama_cpp` 运行时，项目仅运行 GGUF 模型。
- Android 的 Gradle / AGP 版本必须成对调整（Gradle 9.5.0 ↔ AGP 9.3.1，或 Gradle 9.3.1 ↔ AGP 9.1.x）。
- `android/gradle.properties` 中的 `kotlin.incremental=false` 是为了规避工程在 `D:`、pub cache 在 `C:` 时的增量编译缓存错误，同盘后可去掉。
- Web 版没有本地模型文件，由浏览器在加载时下载，依赖 modelscope.cn 返回 `Access-Control-Allow-Origin: *`。

### 项目结构

```
lib/
├── main.dart              # 入口
├── app_services.dart      # 依赖组装：设置、模型、控制器
├── app.dart               # 应用外壳：导航、主题切换
├── core/                  # 业务逻辑（纯 Dart，无 Widget 依赖）
│   ├── model_service.dart # 下载 / 加载 / 生成的状态机
│   ├── translator.dart    # 语种判断、目标语言解析、提示词与清洗
│   ├── chat_controller.dart, translate_controller.dart
│   ├── languages.dart, model_spec.dart, settings_controller.dart
├── pages/                 # 翻译页、对话页
├── widgets/               # 语言菜单、模型状态条等通用组件
└── theme.dart             # Material 3 明暗主题
```

开发约定与已知问题见 [AGENTS.md](AGENTS.md)，产品需求说明见 [DEV.md](DEV.md)。

### 说明与限制

- 首次使用必须联网下载模型；之后除主动重新下载外完全离线。
- 翻译提示词限定「只输出译文」，单次输出上限 1536 tokens，超长文本可能被截断（界面会提示）。
- 0.8B 小模型追求体积与速度，长句和低资源语种的准确性不如大模型，适合日常短文本。
- 翻译与对话共用一个模型实例，同一时间只跑一个生成任务。

### 致谢

[llamadart](https://pub.dev/packages/llamadart) 与 [llama.cpp](https://github.com/ggml-org/llama.cpp) 提供端侧推理；模型来自 [Qwen](https://github.com/QwenLM)（[ModelScope](https://modelscope.cn) 上的 [unsloth/Qwen3.5-0.8B-GGUF](https://modelscope.cn/models/unsloth/Qwen3.5-0.8B-GGUF)）。
