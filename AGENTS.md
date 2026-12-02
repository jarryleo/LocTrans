# AGENTS.md

## What this is

LocTrans is a cross-platform Flutter desktop/mobile/web app that runs a **local GGUF
LLM** (Qwen3.5-0.8B) on-device to do translation and lightweight chat — no cloud model,
no network at runtime except the one-time model download. See `DEV.md` for the product
spec (it is the source of truth for intended UX, written in Chinese).

## Commands

- `flutter pub get` — install deps.
- `flutter analyze` — static analysis + lint (uses `flutter_lints` via `analysis_options.yaml`).
- `flutter test` — run tests (uses fakes in `test/support/fakes.dart`; no real model needed).
- `flutter run` / `flutter build <platform>` — run/build.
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
  - `model_service.dart` — owns download/load/generate lifecycle (`ModelPhase` state machine).
  - `translator.dart` — script detection → target resolution → prompt construction + cleanup.
  - `chat_controller.dart`, `translate_controller.dart` — page-facing controllers over `ModelService`.
  - `model_spec.dart` — the one model, its download URL, size, and hardcoded SHA-256.
  - `languages.dart` — `TargetLanguage` enum (name = persisted key, `promptName` = English prompt word).
- `lib/pages/` — the two screens (translate, chat) + `lib/widgets/` — reusable widgets.
- `lib/theme.dart` — single `AppTheme` with `light`/`dark` `ThemeData` (Material 3).

## Rules and gotchas

- **Model lifecycle is lazy and deliberate.** The app starts *without* loading the model;
  only the first translate/chat request loads it. Don't load the model in startup code.
- **`llamadart` builds only the `llama_cpp` runtime** — the `hooks.user_defines` block in
  `pubspec.yaml` excludes the LiteRT-LM runtime. Keep it that way unless you add a non-GGUF model.
- **Web has no model file** — on `kIsWeb`, `ModelService` is built without a
  `ModelDownloadManager` and the browser fetches the model during load.
- **Network access is granted per platform, and release differs from debug.** `INTERNET` must
  stay in `android/app/src/main/AndroidManifest.xml` — the debug/profile manifests only cover
  the Flutter tool, so a release APK without it cannot download the model. The macOS App Sandbox
  needs `com.apple.security.network.client` in **both** `DebugProfile.entitlements` and
  `Release.entitlements`; without it downloads fail with `Operation not permitted`. iOS and
  Windows need nothing extra (HTTPS URL, no sandbox); the web build relies on modelscope.cn
  returning `Access-Control-Allow-Origin: *`.
- **Model file & checksum are hardcoded in `core/model_spec.dart`.** If you swap the model,
  update `sha256` (every native download is verified against it) and `sizeBytes` together.
- **UI strings are hardcoded Chinese literals** inside the widgets/controllers — there is no
  `.arb`/`intl` localization layer. Match the surrounding style when adding text.
- **Tests use `test/support/fakes.dart`** (`FakeEngine`, `FakeDownloadManager`) instead of the
  real engine; add fake behavior there for new states rather than reaching for the real runtime.
- Controllers persist settings via `shared_preferences` using their `enum.name` as the key
  (`SettingsController`, `TargetLanguage.fromName`). Keep those key/name strings stable.

## Current state / known issues

- `flutter analyze` reports only `deprecated_member_use` info hints: `package:flutter/material.dart`
  is deprecated after 3.47 in favor of `package:material_ui/material_ui.dart`. These are non-blocking;
  no error/warning should remain after edits.
- Some pre-existing `flutter test` cases fail at runtime (model-service phase/error-message,
  controller cleanup, widget labels). They are unrelated to the SDK/`llamadart` compile alignment;
  fix the corresponding product behavior or test expectation rather than forcing the fake runtime.