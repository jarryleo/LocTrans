# AGENTS.md

## What this is

LocTrans is a cross-platform Flutter desktop/mobile/web app that runs a **local GGUF
LLM** (Qwen3.5-0.8B by default, out of the six catalogued models) on-device to do
translation and lightweight chat — no cloud model, no network at runtime except the
one-time model download. See `DEV.md` for the product spec (it is the source of truth
for intended UX, written in Chinese).

## Commands

- `flutter pub get` — install deps.
- `flutter gen-l10n` — regenerate `lib/l10n/app_localizations*.dart` after editing an ARB.
- `flutter analyze` — static analysis + lint (uses `flutter_lints` via `analysis_options.yaml`).
- `flutter test` — run tests (uses fakes in `test/support/fakes.dart`; no real model needed).
- `flutter run` / `flutter build <platform>` — run/build.
- Release artifacts (the Windows installer from `tool\windows_installer.iss`, the Android
  APK and the two zips) are written to `dist\`, which is git-ignored — build products never
  get committed. The published APK is built with `--target-platform android-arm64`: the
  universal build is ~148 MB and packs 32-bit `armeabi-v7a` stubs without llama.cpp libs,
  so it installs on armv7 devices it cannot actually run on. A `kernel_blob.bin` left in
  `build/flutter_assets` by an earlier debug run is copied into every release bundle and
  adds ~16 MB to the installer, so the `.iss` excludes it; a suspiciously large installer
  usually means that file is back.
- Android builds pin **Gradle 9.5.0 / AGP 9.3.1 / KGP 2.4.20** (the Flutter 3.50.1
  template set), with Java 17, `compileSdk`/`targetSdk` 36, `minSdk` 24. AGP 9.3.1 requires
  Gradle >= 9.5.0, so don't lower only one of them — a matching pair is Gradle 9.5.0 + AGP 9.3.1
  (or Gradle 9.3.1 + AGP 9.1.x).
- `android/gradle.properties` sets `kotlin.incremental=false`: this checkout is on `D:` while the
  pub cache is on `C:`, and Kotlin's incremental compiler cannot store cross-drive relative paths
  for plugin sources (`Could not close incremental caches` on `:shared_preferences_android`).
  Remove the flag only when both live on the same drive.

Dart SDK is `^3.10.7` (pinned by the `llamadart` requirement — do not lower it).
The project was verified on **Flutter 3.50.1 / Dart 3.14.0**; the old 3.41.4 / Dart 3.11
and 3.35.1 / Dart 3.9 SDKs on this machine cannot resolve `llamadart 0.24.x`. Keep the
default `flutter`/`dart` on the upgraded 3.50.1 install.

## Architecture

- `lib/main.dart` — entry point; bootstraps services, then runs the app.
- `lib/app_services.dart` — composition root / DI. `bootstrap()` builds `SettingsController`
  and `ModelService` (web vs native paths differ), `AppServices.dispose()` tears everything down.
- `lib/core/` — all business logic as `ChangeNotifier` controllers; **no Flutter widget imports**.
  - `model_service.dart` — owns download/load/generate lifecycle (`ModelPhase` state machine),
    plus model switching: `selectModel()` releases the old model, probes the new file on disk,
    and leaves loading to the next request.
  - `model_spec.dart` — the **model catalog** (`ModelCatalog.models`). Each `ModelSpec` carries
    id, display name, URL, size and SHA-256; adding an entry is all a new model needs.
  - `translator.dart` — script detection → target resolution → prompt construction + cleanup.
  - `chat_controller.dart`, `translate_controller.dart` — page-facing controllers over `ModelService`.
  - `page_navigation.dart` — which shell page is shown, so a page can send the user to settings.
  - `languages.dart` — `TargetLanguage` enum (name = persisted key, `promptName` = English prompt word).
  - `app_language.dart` — `AppLanguage`, the interface languages the ARB files cover, plus their locales.
- `lib/l10n/` — ARB files (`app_en.arb` is the template) and the generated `AppLocalizations`.
- `lib/pages/` — the screens (translate, chat, settings) + `lib/widgets/` — reusable widgets.
- `lib/theme.dart` — single `AppTheme` with `light`/`dark` `ThemeData` (Material 3).

## Rules and gotchas

- **Model lifecycle is lazy and deliberate.** The app starts *without* loading the model;
  only the first translate/chat request loads the selected one. Don't load the model in startup code.
- **GPU offload is fitted, and a card that cannot take the model falls back to the CPU.**
  `defaultModelParams` passes `gpuMemoryFit`, so llama.cpp offloads only the layers that fit the
  card's free video memory. A load that still fails on device memory (Vulkan `allocateMemory`,
  `LlamaGpuMemoryFitException`, …) is unloaded and retried with `device: ComputeDevice.cpu,
  gpuLayers: 0`, and that model is remembered as CPU-only for the session. `usesCpuFallback`
  drives the “改用 CPU” label on the translate and settings pages; never show the user a raw
  GPU allocation error while the CPU can still run the model.
- **Switching models goes through `AppServices.selectModel()`**, which persists the id
  (`SettingsController.modelId`) and calls `ModelService.selectModel()`. That method cancels a
  running download, releases the loaded model, then probes the new file. It refuses while a
  reply is generating, so the engine never changes under a generation.
- **The user picks where the model runs, and a load never moves devices by itself.**
  `LoadMode` (`auto` / `gpu` / `cpu`, persisted as `loadMode` in `core/load_mode.dart`) maps onto
  `ModelParams` in `ModelService._paramsForMode`: `auto` keeps `defaultModelParams` (fit to the
  free VRAM), `gpu` demands `ComputeDevice.gpu` with the same fit (the web runtime rejects the
  fit, so it is cleared there), and `cpu` sets `device: cpu, gpuLayers: 0` and clears the fit.
  `AppServices.selectLoadMode()` persists the choice and calls `ModelService.setLoadMode()`,
  which releases a loaded model so the next request loads under the new plan and leaves a
  streaming reply's model alone. The remembered CPU-only set is consulted only under `auto`,
  and a GPU attempt that fails on device memory, or on a runtime that cannot provide the GPU
  at all, is retried on the CPU and flagged through `usesCpuFallback` — never surface the raw
  GPU error while the CPU can still run the model.
- **Settings recommends a plan from `DeviceReport`.** `ModelService.probeDevice()` runs when
  settings opens and is cached for the session; it asks the engine `isGpuSupported`,
  `getVramInfo` and `listGpuDevices(probeBackends: …)`. `DeviceReport.recommendationFor(modelBytes:)`
  picks `gpu` when the card's free memory covers the model plus the 1 GiB fit margin, `auto`
  when it does not or the card is unknown/macOS, `cpu` with no GPU, and `gpu` on Android/iOS
  where CPU and GPU share memory. The card lists the detected device, the reason and a
  "use this" button. Every string lives in the ARBs, so a new load mode needs them too.
- **`llamadart` builds only the `llama_cpp` runtime** — the `hooks.user_defines` block in
  `pubspec.yaml` excludes the LiteRT-LM runtime. Keep it that way unless you add a non-GGUF model.
- **Web has no model file** — on `kIsWeb`, `ModelService` is built without a
  `ModelDownloadManager` and the browser fetches the model during load. Switching still works
  (the old model is unloaded), but settings cannot report or delete files there.
- **Network access is granted per platform, and release differs from debug.** `INTERNET` must
  stay in `android/app/src/main/AndroidManifest.xml` — the debug/profile manifests only cover
  the Flutter tool, so a release APK without it cannot download the model. The macOS App Sandbox
  needs `com.apple.security.network.client` in **both** `DebugProfile.entitlements` and
  `Release.entitlements`; without it downloads fail with `Operation not permitted`. iOS and
  Windows need nothing extra (HTTPS URL, no sandbox); the web build relies on modelscope.cn
  returning `Access-Control-Allow-Origin: *`.
- **Model files and checksums live in `ModelCatalog` (`core/model_spec.dart`).** Add a `ModelSpec`
  to `ModelCatalog.models` to offer a model; keep id stable (it is persisted), and set
  `sizeBytes`/`sha256` from the host (ModelScope's `repo/files` API reports both; the `resolve`
  address serves the file, the `file/view` page is HTML). Settings lists models through
  `ModelCatalog.bySize` (smallest file first), so a new entry can sit anywhere in `models`.
- **Streamed text is rendered through `widgets/streaming_text.dart`.** It reveals
  arrivals at a steady pace (about 0.45 s behind) and finishes quickly when
  `active` clears, rebuilding only the text so the page keeps its own throttle.
  Pass the full text plus `active`; don't paint raw token chunks straight into a
  `Text` in a page.
- **A single word gets a dictionary entry, not a sentence translation.** `translator.looksLikeWord`
  decides (one run of letters, no digits or punctuation, up to 4 Han characters / 24 letters),
  `wordEntryMessages` asks for a fixed layout — `word /pron/`, then normally one and at most two
  part-of-speech blocks, one or two common senses per block numbered continuously, and a
  `例：`/`译：` pair under each — and `widgets/dictionary_text.dart` parses that layout back into
  rows. Source script selects pinyin, romaji, Revised Romanization or IPA. The prompt layout
  and `parseDictionaryEntry` are a pair: change one and the other. The messages carry a worked
  example turn (`wordEntryExample`) before the user's word on purpose: the 0.8B default ignores the
  layout when it is only described, and follows it when it can finish an example, so keep the sample
  and match it on **both** directions — `_fromChinese` (Chinese headword, Chinese 例： lines) for a
  Chinese word and `_fromOther` (English headword and 例： lines) otherwise, each with the meanings
  and 译： lines in the target. A sample in one fixed language is what made every target come back
  as Chinese; a sample in the target alone still leaves the example sentence in the wrong language.
  The English target is the one exception: `_fromOther[english]` is a French sample, because an
  all-English sample made the model write the 译： line in Chinese. Keep the prompt compact (three
  paragraphs, ~320 tokens) because it is sent on every word. A reply
  that does not parse falls back to plain `StreamingText`, and the result card labels a word request
  with the dictionary label (`resultDefinition`) instead of the translation label
  (`resultTranslation`).
- **UI strings come from `lib/l10n/*.arb` through the generated `AppLocalizations`.** Add a key to
  the template `app_en.arb` (with placeholder metadata) and translate it in every other ARB, then
  run `flutter gen-l10n` (or `flutter pub get`). The generated `lib/l10n/app_localizations*.dart`
  files are checked in and must not be edited by hand. Settings offers `AppLanguage`, persisted as
  `appLanguage` (`system` follows the device, which is the default). `resolveAppLocale` in
  `core/app_language.dart` sends `zh_TW`/`zh_HK`/`zh_MO` to `zh_Hant`, and a device language the
  app does not cover to English — not to the first generated locale, which is Arabic.
  Language names in `TargetLanguage.label` and `AppLanguage.nativeName` are autonyms, so they are
  not translated.
- **`ModelSpec.summary` is a Chinese fallback only.** Settings shows the `modelSummary…` ARB entry
  matched by model id (`_modelSummaryFor`), so a new catalogue model needs those keys too.
- **Tests use `test/support/fakes.dart`** (`FakeEngine`, `FakeDownloadManager`, `testSpec`) instead
  of the real engine; add fake behavior there for new states rather than reaching for the runtime.
  A cached entry only matches the source whose `cacheKey` it was made for, as the real store does.
- **Every catalog model gets a card in settings**, so a test that taps a model's button has to
  scope the finder to that model's `Card` (`modelCard(name)` in `test/widget_test.dart`); a bare
  `find.text('下载')` matches every card that offers a download.
- Controllers persist settings via `shared_preferences` using their `enum.name` as the key
  (`SettingsController`, `TargetLanguage.fromName`). Keep those key/name strings stable;
  `modelId` stores the selected `ModelSpec.id`.

## Current state / known issues

- `flutter analyze` reports only `deprecated_member_use` info hints: `package:flutter/material.dart`
  is deprecated after 3.47 in favor of `package:material_ui/material_ui.dart`. These are non-blocking;
  no error/warning should remain after edits.
- `flutter test` passes. Keep it green: the suite covers the settings download flow, model
  switching, the theme switch, the interface language switch (`test/core/app_language_test.dart`),
  a layout pass over every supported language, the load-mode plan, the hardware recommendation
  (`test/core/load_mode_test.dart`), the model catalogue's completeness
  (`test/core/model_spec_test.dart`), the chat composer's text alignment and the dictionary entry's
  prompt and parser (`test/widgets/dictionary_text_test.dart`). Widget tests pin
  `appLanguage: 'zh'` in `SharedPreferences` because the test binding's device language is English.