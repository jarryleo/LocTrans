# LocTrans

**在本地跑大模型的翻译小工具 —— 译文不离开设备，模型下载完成后全程离线。**
*A small translation app that runs an LLM on your device — translations never leave the machine, and it works fully offline once the model is downloaded.*

[English](#english) · [中文](#中文)

![Flutter](https://img.shields.io/badge/Flutter-3.50.1-02569B?logo=flutter&logoColor=white)
![Platform](https://img.shields.io/badge/Windows%2010%2B%20%7C%20Android%207.0%2B-4C6BF5)
![Model](https://img.shields.io/badge/Model-6%20local%20GGUFs-6B5B95)
![Version](https://img.shields.io/badge/Version-1.2.1-2EA043)

Built with Flutter and [llamadart](https://pub.dev/packages/llamadart) (llama.cpp), running a GGUF model directly on the device. Ships for Windows and Android; the same code builds for macOS / iOS / Linux / Web.

---

## English

### Download

| Platform | File | Notes |
| --- | --- | --- |
| Windows x64 | [LocTrans-Setup-1.2.1-x64.zip](https://github.com/jarryleo/LocTrans/releases/download/1.2.1/LocTrans-Setup-1.2.1-x64.zip) | Unzip and run the installer; Windows 10 or later |
| Android | [LocTrans-1.2.1-release.zip](https://github.com/jarryleo/LocTrans/releases/download/1.2.1/LocTrans-1.2.1-release.zip) | Unzip and install the APK; Android 7.0 (minSdk 24) or later, arm64 |

More builds on the [Releases](https://github.com/jarryleo/LocTrans/releases) page.

> **The installers do not bundle the model.** On first use, open **Settings**, pick one of the six listed models — from Qwen3.5-0.8B (about 508 MB) to Gemma 4 E2B (about 2.9 GB) — and download it. It is loaded into memory on the first request, and no network is needed after that.

### Features

- **Translate page** — source text on top, streamed translation below; copy, paste, clear, and `Ctrl / Cmd + Enter` to translate. The translation is revealed character by character as it arrives.
- **Dictionary entries** — a single word is answered as a dictionary entry instead of a one-line translation: pronunciation (pinyin, romaji, romanization or IPA, picked by the source script), normally one and at most two parts of speech, numbered common senses, and an example with its translation — the entry itself is written in the target language. Longer input keeps the plain translation.
- **Automatic direction** — with Chinese selected as the target, Chinese input is translated into English; every other selection is honoured as-is.
- **14 target languages** — Chinese, English, Japanese, Korean, French, German, Spanish, Portuguese, Italian, Russian, Arabic, Thai, Vietnamese, Indonesian.
- **Chat page** — free-form conversation with the local model, streamed smoothly character by character, copyable, with a "New chat" action.
- **Settings page** — pick and switch between models at any time, listed smallest first, download or delete model files, and choose the interface language and theme.
- **11 interface languages** — English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português, Русский and العربية, with right-to-left layout for Arabic. The app starts in the device language; settings can pin a different one or go back to following the device. Devices set to an uncovered language fall back to English.
- **Lazy model lifecycle** — nothing is loaded at startup; the first request loads the selected model. Downloads show progress, speed and ETA, are verified against SHA-256, and can be released from memory when idle. Switching models releases the old one first.
- **Load mode you control** — settings offers Auto (fit the GPU offload to the free video memory, fall back to the CPU), GPU (insist on the card) and CPU (the safe path). Opening settings probes the hardware and suggests a plan for the selected model.
- **Material 3 UI** — light / dark / system theme, bottom navigation on narrow windows, a rail on wide ones.

### Models

All six are Q4_K_M GGUF files; the sizes are the download sizes.

- **Qwen3.5-0.8B** (default) — 532,517,120 bytes (~508 MB) · `https://modelscope.cn/models/unsloth/Qwen3.5-0.8B-GGUF/resolve/master/Qwen3.5-0.8B-Q4_K_M.gguf` · SHA-256 `bd258782e35f7f458f8aced1adc053e6e92e89bc735ba3be89d38a06121dc517`
- **MiniCPM5-1B** — 688,065,920 bytes (~656 MB) · `https://modelscope.cn/models/OpenBMB/MiniCPM5-1B-GGUF/resolve/master/MiniCPM5-1B-Q4_K_M.gguf` · SHA-256 `81b64d05a23b17b34c475f42b3e72fbde62d4b92cc34541f7a8031d0752deafa`
- **Qwen3.5-2B** — 1,280,835,840 bytes (~1.2 GB) · `https://modelscope.cn/models/unsloth/Qwen3.5-2B-GGUF/resolve/master/Qwen3.5-2B-Q4_K_M.gguf` · SHA-256 `aaf42c8b7c3cab2bf3d69c355048d4a0ee9973d48f16c731c0520ee914699223`
- **Hy-MT3-1.8B** — 1,348,432,160 bytes (~1.3 GB) · `https://modelscope.cn/models/Tencent-Hunyuan/Hy-MT3-1.8B-GGUF/resolve/master/Hy-MT3-1.8B-Q4_K_M.gguf` · SHA-256 `bae6e591103654ff43ef0de7d1492f6e6df1f955505f6bb2cc52e86fc399a942` · translation-only, over 100 languages
- **MiniCPM5-2B** — 1,561,318,368 bytes (~1.5 GB) · `https://modelscope.cn/models/OpenBMB/MiniCPM5-2B-gguf/resolve/master/MiniCPM5-2B-Q4_K_M.gguf` · SHA-256 `ec2d5801640099e97d8d7e8003ad4d81f336e757811f03a26173dddf386602fd`
- **Gemma 4 E2B** — 3,106,738,272 bytes (~2.9 GB) · `https://modelscope.cn/models/unsloth/gemma-4-E2B-it-GGUF/resolve/master/gemma-4-E2B-it-Q4_K_M.gguf` · SHA-256 `740185b21d22ceb83a11c3aa62ad5842ef32c70f6096d756bbee85a1e4ec34b8`

Every entry lives in `ModelCatalog` in `lib/core/model_spec.dart`, and settings lists them smallest file first. To offer another model, add a `ModelSpec` to its `models` list with an id, name, URL, size and checksum; the settings page, remembered choice and download UI follow automatically.

### Build from source

Requires Flutter 3.50.1 / Dart 3.14 (the Dart SDK floor is `^3.10.7`, imposed by llamadart). Android also needs Java 17, Gradle 9.5.0 + AGP 9.3.1, and `compileSdk` / `targetSdk` 36.

```bash
flutter pub get
flutter analyze

# Desktop
flutter run -d windows

# Windows release
flutter build windows --release
# Then build the installer with Inno Setup 6 -> dist\LocTrans-Setup-1.2.1-x64.exe
& "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" tool\windows_installer.iss

# Android release
flutter build apk --release --target-platform android-arm64
# Then zip it for the release -> dist\LocTrans-1.2.1-release.zip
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
├── app.dart               # app shell: navigation
├── core/                  # business logic (plain Dart, no widgets)
│   ├── model_service.dart # download / load / switch / generate state machine
│   ├── model_spec.dart    # model catalog: URL, size and SHA-256 per model
│   ├── translator.dart    # script detection, target resolution, prompts, cleanup
│   ├── chat_controller.dart, translate_controller.dart
│   ├── page_navigation.dart, languages.dart, settings_controller.dart
│   ├── app_language.dart  # interface languages and their locales
│   ├── load_mode.dart     # auto / gpu / cpu, persisted as `loadMode`
├── l10n/                  # app_*.arb entries and the generated AppLocalizations
├── pages/                 # translate page, chat page, settings page
├── widgets/               # language menu, model banner, shared widgets
└── theme.dart             # Material 3 light and dark themes
```

Development conventions and known issues: [AGENTS.md](AGENTS.md). Product spec (Chinese): [DEV.md](DEV.md).

### Notes and limitations

- The first run must download a model (pick one in Settings); afterwards the app is fully offline unless you trigger another download.
- Translations are prompted to output the translation only, capped at 1536 tokens per request — very long input can be truncated, and the UI says so.
- A card with little video memory is handled: the GPU offload is fitted to free video memory first, and a load that still fails on device memory is retried on the CPU and labelled as running on the CPU — in Auto and in GPU mode alike, so choosing GPU never leaves the app unusable.
- The 0.8B model trades accuracy for size and speed; the 2B models (Qwen3.5-2B, MiniCPM5-2B, Gemma 4 E2B) are stronger but need more memory and download time. All of them are tuned for short to medium text, not long documents. Hy-MT3-1.8B is a translation specialist: excellent at its job, poor at small talk.
- Translation and chat share one model instance, so only one generation runs at a time, and switching models releases the old one from memory.

### Credits

On-device inference by [llamadart](https://pub.dev/packages/llamadart) and [llama.cpp](https://github.com/ggml-org/llama.cpp). Models by [Qwen](https://github.com/QwenLM) ([unsloth/Qwen3.5-0.8B-GGUF](https://modelscope.cn/models/unsloth/Qwen3.5-0.8B-GGUF)) and [OpenBMB](https://github.com/OpenBMB) ([MiniCPM5-1B-GGUF](https://modelscope.cn/models/OpenBMB/MiniCPM5-1B-GGUF)) on [ModelScope](https://modelscope.cn).

---

## 中文

### 下载

| 平台 | 文件 | 说明 |
| --- | --- | --- |
| Windows x64 | [LocTrans-Setup-1.2.1-x64.zip](https://github.com/jarryleo/LocTrans/releases/download/1.2.1/LocTrans-Setup-1.2.1-x64.zip) | 解压后运行安装程序，需 Windows 10 及以上 |
| Android | [LocTrans-1.2.1-release.zip](https://github.com/jarryleo/LocTrans/releases/download/1.2.1/LocTrans-1.2.1-release.zip) | 解压后安装 APK，需 Android 7.0（minSdk 24）及以上，arm64 |

更多版本见 [Releases](https://github.com/jarryleo/LocTrans/releases)。

> **安装包不含模型文件。** 首次使用请打开**设置**，从列出的六个模型里选一个下载：从 Qwen3.5-0.8B（约 508 MB）到 Gemma 4 E2B（约 2.9 GB）。第一次翻译或对话时才加载到内存，此后除主动重新下载外完全离线。

### 功能

- **翻译页**：上方输入原文，下方流式输出译文（逐字平滑显示），支持复制、粘贴、清空，`Ctrl / Cmd + Enter` 直接翻译。
- **词典模式**：只查一个词时不再给一行译文，而是按词典排版返回读音（按源语言给拼音、罗马字或 IPA）、词性、编号释义，以及例句与译文，词条统一用目标语言书写；长句仍走普通翻译。
- **自动判断方向**：目标语言选为中文时，输入中文自动翻成英文；其余情况严格按所选目标语言翻译。
- **14 种目标语言**：中文、英语、日语、韩语、法语、德语、西班牙语、葡萄牙语、意大利语、俄语、阿拉伯语、泰语、越南语、印尼语。
- **对话页**：和本地模型自由聊天，回复逐字平滑输出、可复制、可随时「新对话」。
- **设置页**：随时选择、切换本地模型（按文件体积从小到大排列），下载或删除模型文件，并设置界面语言与皮肤（浅色 / 深色 / 跟随系统）。
- **11 种界面语言**：英语、简体中文、繁體中文、日语、韩语、西班牙语、法语、德语、葡萄牙语、俄语、阿拉伯语（阿拉伯语自动使用从右到左排版）。默认跟随系统设备语言，也可在设置里固定一种，或改回跟随系统；系统语言不在支持列表时回退到英语。
- **模型懒加载**：启动时不占内存，第一次翻译或对话才加载所选的模型；下载时显示进度、速度与剩余时间，完成后校验 SHA-256，闲置时可手动「释放内存」；切换模型会先释放旧模型。
- **加载方式可选**：设置页提供「自动 / 显卡 / CPU」三档——自动按可用显存决定卸载层数、分配失败再回退 CPU，显卡档强制走 GPU，CPU 档最稳；打开设置时会按硬件与所选模型大小给出建议。
- **Material 3 UI**：浅色 / 深色 / 跟随系统，窄屏底部导航、宽屏侧边导航。

### 模型

六个都是 Q4_K_M 的 GGUF 文件，大小按下载体积标注。

- **Qwen3.5-0.8B**（默认）— 532,517,120 字节（约 508 MB）· `https://modelscope.cn/models/unsloth/Qwen3.5-0.8B-GGUF/resolve/master/Qwen3.5-0.8B-Q4_K_M.gguf` · SHA-256 `bd258782e35f7f458f8aced1adc053e6e92e89bc735ba3be89d38a06121dc517`
- **MiniCPM5-1B** — 688,065,920 字节（约 656 MB）· `https://modelscope.cn/models/OpenBMB/MiniCPM5-1B-GGUF/resolve/master/MiniCPM5-1B-Q4_K_M.gguf` · SHA-256 `81b64d05a23b17b34c475f42b3e72fbde62d4b92cc34541f7a8031d0752deafa`
- **Qwen3.5-2B** — 1,280,835,840 字节（约 1.2 GB）· `https://modelscope.cn/models/unsloth/Qwen3.5-2B-GGUF/resolve/master/Qwen3.5-2B-Q4_K_M.gguf` · SHA-256 `aaf42c8b7c3cab2bf3d69c355048d4a0ee9973d48f16c731c0520ee914699223`
- **Hy-MT3-1.8B** — 1,348,432,160 字节（约 1.3 GB）· `https://modelscope.cn/models/Tencent-Hunyuan/Hy-MT3-1.8B-GGUF/resolve/master/Hy-MT3-1.8B-Q4_K_M.gguf` · SHA-256 `bae6e591103654ff43ef0de7d1492f6e6df1f955505f6bb2cc52e86fc399a942` · 翻译专用，支持上百种语言
- **MiniCPM5-2B** — 1,561,318,368 字节（约 1.5 GB）· `https://modelscope.cn/models/OpenBMB/MiniCPM5-2B-gguf/resolve/master/MiniCPM5-2B-Q4_K_M.gguf` · SHA-256 `ec2d5801640099e97d8d7e8003ad4d81f336e757811f03a26173dddf386602fd`
- **Gemma 4 E2B** — 3,106,738,272 字节（约 2.9 GB）· `https://modelscope.cn/models/unsloth/gemma-4-E2B-it-GGUF/resolve/master/gemma-4-E2B-it-Q4_K_M.gguf` · SHA-256 `740185b21d22ceb83a11c3aa62ad5842ef32c70f6096d756bbee85a1e4ec34b8`

六个都登记在 `lib/core/model_spec.dart` 的 `ModelCatalog` 里，设置页按文件体积从小到大排列。要再增一个模型，只需往 `models` 列表加一条 `ModelSpec`（id、名称、地址、大小、校验值），设置页、记住用户的选择、下载界面都会自动跟上。

### 从源码构建

要求：Flutter 3.50.1 / Dart 3.14（Dart SDK 下限为 `^3.10.7`，由 llamadart 决定）；Android 另需 Java 17，Gradle 9.5.0 + AGP 9.3.1，`compileSdk` / `targetSdk` 36。

```bash
flutter pub get
flutter analyze

# 桌面运行
flutter run -d windows

# Windows 发布包
flutter build windows --release
# 再用 Inno Setup 6 打安装包，产物为 dist\LocTrans-Setup-1.2.1-x64.exe
& "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" tool\windows_installer.iss

# Android 发布包（打出来的 APK 是 arm64 单包，压缩后为 dist\LocTrans-1.2.1-release.zip）
flutter build apk --release --target-platform android-arm64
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
├── app.dart               # 应用外壳：导航
├── core/                  # 业务逻辑（纯 Dart，无 Widget 依赖）
│   ├── model_service.dart # 下载 / 加载 / 切换 / 生成的状态机
│   ├── model_spec.dart    # 模型目录：每个模型的地址、大小、SHA-256
│   ├── translator.dart    # 语种判断、目标语言解析、提示词与清洗
│   ├── chat_controller.dart, translate_controller.dart
│   ├── page_navigation.dart, languages.dart, settings_controller.dart
│   ├── app_language.dart  # 界面语言清单与 Locale 映射
│   ├── load_mode.dart     # 自动 / 显卡 / CPU 三档加载方式
├── l10n/                  # app_*.arb 词条与生成的 AppLocalizations
├── pages/                 # 翻译页、对话页、设置页
├── widgets/               # 语言菜单、模型状态条等通用组件
└── theme.dart             # Material 3 明暗主题
```

开发约定与已知问题见 [AGENTS.md](AGENTS.md)，产品需求说明见 [DEV.md](DEV.md)。

### 说明与限制

- 首次使用必须联网下载模型（在设置页选择）；之后除主动重新下载外完全离线。
- 翻译提示词限定「只输出译文」，单次输出上限 1536 tokens，超长文本可能被截断（界面会提示）。
- 显存很小的显卡也能用：加载前按可用显存决定放多少层到显卡，若仍分配失败会改用 CPU 运行并标注当前在 CPU 上跑——自动与显卡两档都是如此，选显卡也不会让应用无法使用。
- Qwen3.5-0.8B 追求体积与速度；2B 那一档（Qwen3.5-2B、MiniCPM5-2B、Gemma 4 E2B）能力更强，但更占内存、下载更久。它们都适合短到中等长度的文本，不适合长文档。Hy-MT3-1.8B 是翻译专用模型：翻译很稳，闲聊不行。
- 翻译与对话共用一个模型实例，同一时间只跑一个生成任务；切换模型会先释放旧模型占用的内存。

### 致谢

[llamadart](https://pub.dev/packages/llamadart) 与 [llama.cpp](https://github.com/ggml-org/llama.cpp) 提供端侧推理；模型来自 [Qwen](https://github.com/QwenLM)（[unsloth/Qwen3.5-0.8B-GGUF](https://modelscope.cn/models/unsloth/Qwen3.5-0.8B-GGUF)）与 [OpenBMB](https://github.com/OpenBMB)（[MiniCPM5-1B-GGUF](https://modelscope.cn/models/OpenBMB/MiniCPM5-1B-GGUF)），均发布于 [ModelScope](https://modelscope.cn)。
